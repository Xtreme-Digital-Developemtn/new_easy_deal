import 'package:easy_localization/easy_localization.dart';

import '../../../../core/utils/app_consts/session_cache.dart';
import '../../../../core/utils/enums.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../../main_imports.dart';
import '../../../profile/presentation/view_model/profile_cubit.dart';
import '../../../request_details/data/repos/request_repo.dart';
import '../../data/config/request_rules.dart';
import '../../data/models/all_request_model.dart';
import '../../data/repos/requests_repo.dart';
import 'requests_states.dart';
import 'requests_tab_data.dart';

/// خطأ جوّاني بنرميه من دوال التحميل الفرعية عشان نوصّل رسالة الفشل
/// للمستخدم زي ما هي، من غير بادئة "Exception:".
class RequestsFetchException implements Exception {
  final String message;

  RequestsFetchException(this.message);

  @override
  String toString() => message;
}

class RequestsCubit extends Cubit<RequestsStates> {
  RequestsCubit(this.requestsRepo, this.requestDetailsRepo)
    : super(RequestsInitState());

  final RequestsRepo requestsRepo;

  /// نفس الـ repo اللي بتستخدمه شاشة التفاصيل، عشان الأكشنز من الـ popup
  /// تسوي بالظبط نفس النداءات (تحديث حالة / حفظ في العقارات المباشرة).
  final RequestDetailsRepo requestDetailsRepo;

  static RequestsCubit get(context) => BlocProvider.of(context);

  static const int _pageSize = 100;

  // ================= التابات =================

  final Map<RequestType, RequestsTabData> _tabs = {
    for (final type in RequestType.values) type: RequestsTabData(),
  };

  RequestsTabData _tab(RequestType type) => _tabs[type]!;
  RequestsTabData get _currentTab => _tab(currentType);

  /// التابات الفرعية (بواسطتي / المرسلة / المستلمة) بتظهر للوسيط بس،
  /// والعميل بيشوف قائمة واحدة فيها كل طلباته.
  bool get isBroker => SessionCache.isBroker;

  /// العميل بيبدأ (ويفضل) على قائمة «المستلمة» لأنها هي الوحيدة اللي بترجع
  /// طلباته كلها من غير فلترة محلية على الوسطاء المعيّنين.
  RequestType currentType =
      CacheHelper.getData(key: SessionCache.userRoleKey) == 'broker'
      ? RequestType.assigned
      : RequestType.received;

  bool isLoadingMore = false;

  Map<String, dynamic>? _currentFilters;

  List<RequestItem> get assignedRequests => _tab(RequestType.assigned).items;
  List<RequestItem> get sentRequests => _tab(RequestType.sent).items;
  List<RequestItem> get receivedRequests => _tab(RequestType.received).items;
  set receivedRequests(List<RequestItem> items) =>
      _tab(RequestType.received).items = items;

  List<RequestItem> get currentList => _currentTab.items;
  List<String?>? get currentReceiverNames =>
      currentType == RequestType.assigned ? _currentTab.receiverNames : null;
  int get currentOffset => _currentTab.offset;
  bool get currentHasMore => _currentTab.hasMore;

  /// العدد = الكروت اللي بنعرضها فعلًا، فالبادج والقايمة مايختلفوش أبدًا.
  int get assignedCount => assignedRequests.length;
  int get sentCount => sentRequests.length;
  int get receivedCount => receivedRequests.length;

  /// الرقم اللي بيظهر جنب «الطلبات» فوق. تاب «المستلمة» بيجي مفلتر من
  /// السيرفر فعدده مضبوط، أما «بواسطتي» و«المرسلة» فبيتفلتروا محليًا
  /// فبنعرض عدد الكروت المحمّلة فعلًا بدل عدد السيرفر الكلي.
  int get displayCount {
    if (currentType != RequestType.received) return currentList.length;
    return RequestsTabData.toIntOrNull(_currentTab.model?.data.count) ??
        receivedRequests.length;
  }

  void changeType(RequestType type) {
    if (currentType == type) return;
    currentType = type;
    final model = _currentTab.model;
    if (model != null) emit(GetAllRequestsSuccessState(model));
  }

  // ================= الفلترة المحلية =================

  static bool _isSameId(dynamic a, dynamic b) {
    if (a == null || b == null) return false;
    final numA = num.tryParse(a.toString());
    final numB = num.tryParse(b.toString());
    if (numA != null && numB != null) return numA == numB;
    return a.toString() == b.toString();
  }

  static Iterable<AssignedBroker> _assignmentsSentBy(
    RequestItem request,
    dynamic userId,
  ) => request.assignedBrokers.where(
    (broker) => _isSameId(broker.senderId, userId),
  );

  /// `senderId` بتاع صف الإسناد اللي الكارت بيمثّله، بيتبعت لشاشة التفاصيل
  /// عشان صلاحية البيانات الحساسة (زي assignedBrokerSenderId في الويب):
  /// - المستلمة: الإسناد اللي brokerId بتاعه هو الوسيط الحالي.
  /// - المسندة: الإسناد اللي senderId بتاعه هو المستخدم الحالي.
  /// - المرسلة: مفيش صف إسناد.
  dynamic assignedBrokerSenderIdFor(RequestItem request) {
    switch (currentType) {
      case RequestType.received:
        final brokerId = CacheHelper.getData(key: StorageKeys.brokerId);
        return request.assignedBrokers
            .where((broker) => _isSameId(broker.brokerId, brokerId))
            .firstOrNull
            ?.senderId;
      case RequestType.assigned:
        final userId = CacheHelper.getData(key: StorageKeys.userId);
        return _assignmentsSentBy(request, userId).firstOrNull?.senderId;
      case RequestType.sent:
        return null;
    }
  }

  /// الكروت اللي بتتعرض من صفحة السيرفر حسب التاب.
  static VisibleRequests _visibleRequests(
    RequestType type,
    List<RequestItem> requests,
    dynamic userId,
  ) {
    switch (type) {
      case RequestType.assigned:
        return _expandAssignments(requests, userId);

      // الفلترة بـ`user.id` احتياطي لو فلتر `userId` في السيرفر ما اشتغلش
      // (زي ما بيحصل في «بواسطتي»).
      case RequestType.sent:
        return VisibleRequests([
          for (final request in requests)
            if (_isSameId(request.user.id, userId)) request,
        ]);

      case RequestType.received:
        return VisibleRequests(requests);
    }
  }

  /// السيرفر مش بيفلتر «بواسطتي» بـ`senderId` فعلًا، فبنفلتر محليًا على
  /// `assignedBrokers`. الطلب المتعيّن لأكتر من وسيط بيظهر كارت لكل إسناد
  /// بدل ما يتجمّع في كارت واحد.
  static VisibleRequests _expandAssignments(
    List<RequestItem> requests,
    dynamic userId,
  ) {
    final items = <RequestItem>[];
    final receiverNames = <String?>[];
    for (final request in requests) {
      for (final broker in _assignmentsSentBy(request, userId)) {
        items.add(request);
        receiverNames.add(broker.receiverName?.toString());
      }
    }
    return VisibleRequests(items, receiverNames);
  }

  // ================= التحميل =================

  static String _errorMessage(Object error) => error is RequestsFetchException
      ? error.message
      : LangKeys.somethingWentWrong.tr();

  static dynamic _profileUserId(BuildContext context) =>
      ProfileCubit.get(context).clientProfileModel?.data?.id;

  Future<void> fetchAllTypes({
    required BuildContext context,
    Map<String, dynamic>? filters,
  }) async {
    isLoadingMore = false;
    for (final tab in _tabs.values) {
      tab.reset();
    }
    _currentFilters = filters;
    currentType = isBroker ? RequestType.assigned : RequestType.received;
    emit(GetAllRequestsLoadingState());

    final userId = _profileUserId(context);
    if (userId == null) {
      emit(GetAllRequestsErrorState(LangKeys.somethingWentWrong.tr()));
      return;
    }

    Future<void> fetchFirstPage(RequestType type) async {
      final result = await requestsRepo.getAllRequests(
        limit: _pageSize,
        offset: 0,
        type: type,
        context: context,
        filters: filters,
      );
      final page = result.fold(
        (failure) => throw RequestsFetchException(failure.errMessage),
        (data) => data,
      );
      _tab(
        type,
      ).setFirstPage(page, _visibleRequests(type, page.data.data, userId));
    }

    try {
      await fetchFirstPage(RequestType.received);

      // تابات «بواسطتي» و«المرسلة» للوسيط بس، فمفيش داعي نحمّلهم للعميل
      // (كانوا بيتبعتوا 3 نداءات بنفس الكويري بالظبط).
      if (!isBroker) {
        emit(GetAllRequestsSuccessState(_tab(RequestType.received).model!));
        return;
      }

      await Future.wait([
        fetchFirstPage(RequestType.sent),
        fetchFirstPage(RequestType.assigned),
      ]);

      currentType = RequestType.assigned;
      emit(GetAllRequestsSuccessState(_currentTab.model!));
    } catch (e) {
      emit(GetAllRequestsErrorState(_errorMessage(e)));
    }
  }

  Future<void> loadMore({required BuildContext context}) async {
    if (isLoadingMore || !currentHasMore) return;
    final model = _currentTab.model;
    if (model == null) return;

    isLoadingMore = true;
    emit(GetAllRequestsSuccessState(model));

    // فشل التحميل الإضافي مالازمش يمسح القائمة اللي ظاهرة قدام المستخدم،
    // فبنعرض توست وبنسيب البيانات مكانها.
    void keepListAndNotify(String message) {
      isLoadingMore = false;
      if (context.mounted) {
        Toast.showErrorToast(msg: message, context: context);
      }
      emit(GetAllRequestsSuccessState(model));
    }

    try {
      final userId = _profileUserId(context);
      final result = await requestsRepo.getAllRequests(
        limit: _pageSize,
        offset: currentOffset,
        type: currentType,
        context: context,
        filters: _currentFilters,
      );

      result.fold((failure) => keepListAndNotify(failure.errMessage), (page) {
        _currentTab.addPage(
          page,
          _visibleRequests(currentType, page.data.data, userId),
        );
        isLoadingMore = false;
        emit(GetAllRequestsSuccessState(_currentTab.model!));
      });
    } catch (e) {
      keepListAndNotify(_errorMessage(e));
    }
  }

  // ================= أكشنز الطلب من الـ popup (زي تفاصيل الطلب) =================

  /// التحميل مربوط بـ (الطلب + الأكشن) نفسه، فالزرار التاني مبيتأثرش.
  /// المفتاح بيتكون من id الطلب + نوع الأكشن من الـ UI.
  final Set<String> _runningActions = {};

  /// بينفّذ الأكشن مرة واحدة: الضغط التاني على نفس الزرار بيتجاهل لحد ما
  /// الأول يخلص.
  Future<void> _runOnce(
    String actionKey,
    Future<void> Function() action,
  ) async {
    if (!_runningActions.add(actionKey)) return;
    try {
      await action();
    } finally {
      _runningActions.remove(actionKey);
    }
  }

  /// طلبات البيع مفيهاش تعيين لوسيط (زي تفاصيل الطلب بالظبط).
  bool canAssignBroker(RequestItem request) =>
      !RequestRules.isSell(request.type);

  /// زرار حفظ في العقارات المباشرة بيظهر بس للعميل ولطلبات بيع/تأجير.
  bool canMakeUnit(RequestItem request) =>
      RequestRules.isSellType(request.type) &&
      RequestRules.isClient(request.user.role);

  Future<void> updateRequestStatus({
    required RequestItem request,
    required String status,
    required String actionKey,
  }) => _runOnce(actionKey, () async {
    emit(UpdateRequestStatusLoadingState());
    final userId =
        request.user.id ?? CacheHelper.getData(key: StorageKeys.userId) ?? '';
    final result = await requestDetailsRepo.updateRequestStatus(
      requestId: request.id,
      status: status,
      userId: userId.toString(),
      unitId: request.id.toString(),
    );

    result.fold(
      (failure) => emit(UpdateRequestStatusErrorState(failure.errMessage)),
      (data) {
        _applyStatusToLists(request.id, data.data?.status ?? status);
        emit(
          UpdateRequestStatusSuccessState(
            data.message ?? LangKeys.statusUpdatedSuccessfully.tr(),
          ),
        );
      },
    );
  });

  Future<void> makeUnit({
    required RequestItem request,
    required String actionKey,
  }) => _runOnce(actionKey, () async {
    final brokerId = RequestsTabData.toIntOrNull(
      CacheHelper.getData(key: StorageKeys.brokerId),
    );
    if (brokerId == null) {
      emit(MakeUnitErrorState(LangKeys.brokerDataNotFound.tr()));
      return;
    }

    emit(MakeUnitLoadingState());
    final result = await requestDetailsRepo.makeUnit(
      requestId: request.id,
      brokerId: brokerId,
    );

    result.fold(
      (failure) => emit(MakeUnitErrorState(failure.errMessage)),
      (data) => emit(
        MakeUnitSuccessState(data.message ?? LangKeys.savedToDirectUnits.tr()),
      ),
    );
  });

  void _applyStatusToLists(int requestId, dynamic status) {
    for (final tab in _tabs.values) {
      tab.items = [
        for (final item in tab.items)
          item.id == requestId ? item.copyWith(status: status) : item,
      ];
    }
  }
}
