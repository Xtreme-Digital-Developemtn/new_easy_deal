import 'package:easy_localization/easy_localization.dart';
import '../../data/models/replies_model.dart';
import '../../data/models/request_details_model.dart';
import '../../data/models/sent_responses_model.dart';
import '../../data/models/make_unit_model.dart';
import '../../data/models/recommended_model.dart';
import '../../data/models/update_status_model.dart';
import '../../data/models/request_history_model.dart';
import '../../../../core/utils/app_consts/session_cache.dart';
import '../../../../core/errors/error_messages.dart';
import '../../data/config/package_limit.dart';
import '../../data/config/reply_table_columns.dart';
import '../../data/config/reply_units_logic.dart';

import '../../../../main_imports.dart';
import '../../data/repos/request_repo.dart';
import 'request_details_states.dart';

class RequestDetailsCubit extends Cubit<RequestDetailsStates> {
  RequestDetailsCubit(this.requestDetailsRepo)
    : super(RequestDetailsInitState());

  RequestDetailsRepo? requestDetailsRepo;
  static RequestDetailsCubit get(context) => BlocProvider.of(context);

  RequestDetailsModel? requestDetailsModel;
  UpdateStatusModel? updateStatusModel;
  bool isUpdatingRequestStatus = false;
  int? _parseId(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return int.tryParse(v.toString());
  }

  Future<void> requestDetails({required int requestId}) async {
    if (state is GetRequestDetailsLoadingState) return;
    emit(GetRequestDetailsLoadingState());
    var result = await requestDetailsRepo!.requestDetails(requestId: requestId);
    return result.fold(
      (failure) {
        emit(GetRequestDetailsErrorState(failure.errMessage));
      },
      (data) async {
        requestDetailsModel = data;
        // لو التاب المختار مبقاش ظاهر (اتغير نوع الطلب/الدور) نرجع لنظرة عامة
        if (!visibleTabs.contains(selectedTab)) {
          selectedTab = RequestDetailsTab.overview;
        }
        emit(GetRequestDetailsSuccessState(data));
        // بنجيب بيانات التابات الظاهرة بس — نفس شروط ظهورها في الويب
        loadVisibleTabsData(requestId: requestId);
      },
    );
  }

  Future<void> updateRequestStatus({
    required int requestId,
    required String status,
    required String userId,
    required String unitId,
  }) async {
    if (isUpdatingRequestStatus) return;
    isUpdatingRequestStatus = true;
    emit(UpdateRequestStatusLoadingState());

    var result = await requestDetailsRepo!.updateRequestStatus(
      requestId: requestId,
      status: status,
      userId: userId,
      unitId: unitId,
    );

    result.fold(
      (failure) {
        isUpdatingRequestStatus = false;
        emit(UpdateRequestStatusErrorState(failure.errMessage));
      },
      (data) {
        updateStatusModel = data;
        requestDetailsModel?.data?.status = data.data?.status ?? status;
        isUpdatingRequestStatus = false;
        emit(UpdateRequestStatusSuccessState(data));
      },
    );
  }

  // ================= Make Unit (حفظ في العقارات المباشرة) =================
  MakeUnitModel? makeUnitModel;
  bool isMakingUnit = false;

  // ================= متغيرات الصلاحيات (render-request.component) =================
  // الـ role والـ type والـ status بتتقارن بعد lowercase زي ما الدليل بيقول.

  String? get _requestType =>
      requestDetailsModel?.data?.type?.trim().toLowerCase();
  String? get _requestStatus =>
      requestDetailsModel?.data?.status?.trim().toLowerCase();
  String? get _ownerRole =>
      requestDetailsModel?.data?.user?.role?.trim().toLowerCase();

  /// المستخدم الحالي هو صاحب الطلب (`user.id == request.user.id`)
  bool get isOwner {
    final ownerId = requestDetailsModel?.data?.user?.id;
    final currentUserId = SessionCache.userId;
    return ownerId != null && currentUserId != null && ownerId == currentUserId;
  }

  /// `canReply = !isOwner`
  bool get canReply => !isOwner;

  /// طلبات البيع والتأجير (sell / rent_out) مفيهاش ردود ولا توصيات
  bool get isSellType => _requestType == 'sell' || _requestType == 'rent_out';

  bool get isBroker => SessionCache.role == 'broker';
  bool get isClient => SessionCache.role == 'client';
  bool get isFinished => _requestStatus == 'finished';

  /// زرار "طلب منتهي": صاحب الطلب والحالة new أو in_processing
  bool get canFinishRequest =>
      isOwner && (_requestStatus == 'new' || _requestStatus == 'in_processing');

  /// زرار "بدء المعالجة": وسيط والحالة new
  bool get canStartProcessing => isBroker && _requestStatus == 'new';

  /// زرار واتساب صاحب الطلب: وسيط ومش صاحب الطلب
  bool get canWhatsAppOwner => isBroker && canReply;

  /// نفس shouldHideMakeUnitButton() في الويب:
  /// 1. صاحب الطلب: الزرار يظهر.
  /// 2. فيه إسناد role بتاعه broker و senderId بتاعه مش المستخدم الحالي: يختفي.
  /// 3. request.receiverRole == broker: يختفي.
  /// 4. غير كده: يظهر.
  /// يعني الوسيط يحفظ الطلب كوحدة بس لو العميل بعته له مباشرة.
  bool get shouldHideMakeUnitButton {
    if (isOwner) return false;
    final data = requestDetailsModel?.data;
    final currentUserId = SessionCache.userId;
    final hasOtherBrokerSender = (data?.assignedBrokers ?? const [])
        .whereType<Map>()
        .any((b) =>
            b['role']?.toString().trim().toLowerCase() == 'broker' &&
            _parseId(b['senderId']) != currentUserId);
    final receiverIsBroker =
        data?.receiverRole?.trim().toLowerCase() == 'broker';
    return hasOtherBrokerSender || receiverIsBroker;
  }

  /// "إرسال لوسطاء" ظاهر دايماً، لكن الطلب المنتهي ممنوع يتبعت
  bool get canNavigateToAssign => !isFinished;

  /// كارت "عدد الردود": `numberOfReplies`، ولو مفيش قيمة والمستخدم client
  /// إجمالي عدد الردود من قائمة الردود، وفي غير كده 0.
  int get repliesCountForCard {
    final fromRequest = _parseId(requestDetailsModel?.data?.numberOfReplies);
    if (fromRequest != null && fromRequest != 0) return fromRequest;
    return isClient ? repliesTotalCount : 0;
  }

  /// `senderId` بتاع صف الإسناد اللي الوسيط فتح منه الطلب (من جدول الطلبات
  /// المستلمة أو المسندة). `null` لو الطلب اتفتح من مكان تاني.
  int? assignedBrokerSenderId;

  /// البيانات الحساسة الخمسة (اسم وتليفون المالك، رقم العقار، رقم الوحدة،
  /// العنوان التفصيلي) بتظهر لشخصين بس — نفس canViewSensitiveAttributes في
  /// request-overview.component.ts على الويب، وبنفس الترتيب:
  /// 1. مفيش طلب أو مفيش مستخدم مسجل دخول: تختفي.
  /// 2. المستخدم هو صاحب الطلب: تظهر.
  /// 3. صاحب الطلب client والصف اللي اتفتح منه الطلب هو الطلب اللي العميل
  ///    نفسه بعته للوسيط (assignedBrokerSenderId == request.user.id): تظهر.
  /// 4. أي حالة تانية: تختفي.
  bool get canViewSensitiveAttributes {
    final requestUser = requestDetailsModel?.data?.user;
    final currentUserId = _parseId(CacheHelper.getData(key: StorageKeys.userId));
    if (requestUser == null || currentUserId == null) return false;

    final ownerId = requestUser.id;
    if (ownerId != null && ownerId == currentUserId) return true;

    final ownerRole = requestUser.role?.trim().toLowerCase();
    if (ownerRole == 'client' &&
        ownerId != null &&
        assignedBrokerSenderId == ownerId) {
      return true;
    }
    return false;
  }

  /// "حفظ في العقارات المباشرة": وسيط + نوع الطلب sell/rent_out + صاحب الطلب
  /// client + shouldHideMakeUnitButton() = false
  bool get canMakeUnit =>
      isBroker &&
      isSellType &&
      _ownerRole == 'client' &&
      !shouldHideMakeUnitButton;

  Future<void> makeUnit({required int requestId, int? brokerId}) async {
    if (isMakingUnit) return;
    final int? effectiveBrokerId =
        brokerId ?? _parseId(CacheHelper.getData(key: StorageKeys.brokerId));
    if (effectiveBrokerId == null) {
      emit(MakeUnitErrorState(LangKeys.brokerDataNotFound.tr()));
      return;
    }

    isMakingUnit = true;
    emit(MakeUnitLoadingState());

    final result = await requestDetailsRepo!.makeUnit(
      requestId: requestId,
      brokerId: effectiveBrokerId,
    );

    result.fold(
      (failure) {
        isMakingUnit = false;
        emit(MakeUnitErrorState(failure.errMessage));
      },
      (data) {
        makeUnitModel = data;
        isMakingUnit = false;
        emit(MakeUnitSuccessState(data));
        // ريفرش للطلب بعد الحفظ عشان البيانات والتابات تتحدث
        requestDetails(requestId: requestId);
      },
    );
  }

  /// بيانات المرسل في كارت الاسم والتليفون (نفس getSender() في الويب):
  /// 1. لو فيه assignedBrokerSenderId: عنصر assignedBrokers اللي senderId
  ///    بتاعه يساوي القيمة دي.
  /// 2. لو المستخدم هو صاحب الطلب: اسمه وتليفونه هو.
  /// 3. غير كده: عنصر assignedBrokers اللي brokerId بتاعه يساوي brokerId
  ///    المستخدم الحالي.
  /// `null` لو مفيش عنصر مطابق (الاسم والتليفون بيظهروا "غير متوفر").
  RequestSender? get sender {
    final data = requestDetailsModel?.data;
    if (data == null) return null;
    final brokers = (data.assignedBrokers ?? const []).whereType<Map>();

    RequestSender? fromAssignment(Map? entry) => entry == null
        ? null
        : RequestSender(
            name: entry['name']?.toString(),
            phone: entry['phone']?.toString(),
            role: entry['role']?.toString(),
            senderId: _parseId(entry['senderId']),
          );

    if (assignedBrokerSenderId != null) {
      return fromAssignment(brokers
          .where((b) => _parseId(b['senderId']) == assignedBrokerSenderId)
          .firstOrNull);
    }

    final currentUserId = _parseId(CacheHelper.getData(key: StorageKeys.userId));
    if (currentUserId != null && data.user?.id == currentUserId) {
      return RequestSender(
        name: data.user?.name,
        phone: data.user?.phone,
        role: data.user?.role,
      );
    }

    final currentBrokerId =
        _parseId(CacheHelper.getData(key: StorageKeys.brokerId));
    if (currentBrokerId == null) return null;
    return fromAssignment(brokers
        .where((b) => _parseId(b['brokerId']) == currentBrokerId)
        .firstOrNull);
  }

  /// لابل كارت الاسم بيتغير على حسب role المرسل
  String get requestUserNameLabel {
    final role = sender?.role?.trim().toLowerCase();
    if (role == 'client') return LangKeys.clientName.tr();
    if (role == 'broker') return LangKeys.brokerName.tr();
    return LangKeys.genericName.tr();
  }

  // ================= التابات =================
  RequestDetailsTab selectedTab = RequestDetailsTab.overview;

  /// شروط ظهور التابات (render-request.component.html):
  /// - نظرة عامة والسجل: دايماً.
  /// - توصيات الوحدات: canReply و مش isSellType و isBroker.
  /// - الردود المستلمة: مش isSellType.
  /// - الردود المرسلة (المعلقة): isBroker و مش isSellType.
  bool get showRecommendationsTab => canReply && !isSellType && isBroker;
  bool get showRepliesTab => !isSellType;
  bool get showPendingRepliesTab => isBroker && !isSellType;

  List<RequestDetailsTab> get visibleTabs => [
        RequestDetailsTab.overview,
        if (showRecommendationsTab) RequestDetailsTab.recommendations,
        RequestDetailsTab.history,
        if (showRepliesTab) RequestDetailsTab.replies,
        if (showPendingRepliesTab) RequestDetailsTab.pendingReplies,
      ];

  void changeTab(RequestDetailsTab tab) {
    selectedTab = visibleTabs.contains(tab) ? tab : RequestDetailsTab.overview;
    emit(RequestDetailsChangeTabState());
    final requestId = requestDetailsModel?.data?.id;
    if (selectedTab == RequestDetailsTab.history &&
        requestId != null &&
        requestHistory == null &&
        !isLoadingHistory) {
      getRequestHistory(requestId: requestId);
    }
  }

  /// بيجيب بيانات التابات الظاهرة بس، عشان ما نبعتش طلبات لتابات مخفية
  void loadVisibleTabsData({required int requestId}) {
    if (showRepliesTab) getReplies(requestId: requestId);
    if (showPendingRepliesTab) getSentResponses(requestId: requestId);
    if (showRecommendationsTab) getRecommendedUnits(requestId: requestId);
    if (selectedTab == RequestDetailsTab.history) {
      getRequestHistory(requestId: requestId);
    }
  }

  /// "إرسال لوسطاء": لو الطلب finished بيظهر تحذير ومفيش انتقال.
  /// بترجع true لو مسموح بالانتقال لشاشة الإسناد.
  bool tryOpenAssignToBrokers() {
    if (canNavigateToAssign) return true;
    emit(RequestDetailsWarningState(LangKeys.cannotAssignFinishedRequest.tr()));
    return false;
  }

  // ================= السجل (request-history) =================
  /// `null` = لسه ما اتحملش
  List<RequestHistoryItem>? requestHistory;
  bool isLoadingHistory = false;

  Future<void> getRequestHistory({required int requestId}) async {
    if (isLoadingHistory) return;
    isLoadingHistory = true;
    emit(GetRequestHistoryLoadingState());
    final result =
        await requestDetailsRepo!.getRequestHistory(requestId: requestId);
    isLoadingHistory = false;
    result.fold(
      (failure) => emit(GetRequestHistoryErrorState(failure.errMessage)),
      (items) {
        requestHistory = items;
        emit(GetRequestHistorySuccessState());
      },
    );
  }

  /// أحداث الإسناد (`Assign`) مخفية عن الوسيط اللي مش صاحب الطلب، عشان
  /// ما يعرفش الطلب اتبعت لمين تاني. باقي الأحداث ظاهرة للكل.
  List<RequestHistoryItem> get visibleHistory {
    final items = requestHistory ?? const <RequestHistoryItem>[];
    final hideAssign = isBroker && !isOwner;
    if (!hideAssign) return items;
    return items.where((e) => e.status != 'Assign').toList();
  }

  /// شريط "عدد الردود" فوق السجل: للوسيط بس، والعدد مجموع numberOfReplies
  /// في كل أحداث السجل.
  int get historyRepliesCount => (requestHistory ?? const <RequestHistoryItem>[])
      .fold(0, (sum, e) => sum + (e.numberOfReplies ?? 0));

  // ================= جداول الردود / المعلقة / التوصيات =================
  // الفلاتر الافتراضية زي الويب: المصدر "own" والكمبوند "all".
  UnitSourceFilter repliesSource = UnitSourceFilter.own;
  CompoundFilter repliesCompound = CompoundFilter.all;
  UnitSourceFilter pendingSource = UnitSourceFilter.own;
  CompoundFilter pendingCompound = CompoundFilter.all;
  UnitSourceFilter recommendedSource = UnitSourceFilter.own;
  CompoundFilter recommendedCompound = CompoundFilter.all;

  final Set<int> selectedReplyUnitIds = {};
  final Set<int> selectedRecommendedUnitIds = {};

  /// بعد نجاح الرد الزرار بيتقفل (isReplied في الويب) — لكل تاب لوحده
  bool isRepliedFromReplies = false;
  bool isRepliedFromRecommendations = false;
  bool isSendingReply = false;

  /// "تم التعامل" بيختفي بعد ما العميل يضغطه في الجلسة دي
  bool dealClicked = false;

  String get _role => SessionCache.role;

  // ---------- الردود ----------
  /// الردود فيها وحدات خالص (قبل الفلتر)
  bool get hasAnyReplies => repliesList.isNotEmpty;

  /// صفوف "الردود" بعد فلتر المصدر والكمبوند. الرد اللي مالوش وحدات بعد
  /// الفلتر بيختفي.
  List<ReplyUnitRow> get filteredReplyRows => [
        for (final reply in repliesList)
          for (final unit in reply.units ?? const <Units>[])
            if (unit.raw != null &&
                ReplyUnitsLogic.matchesFilters(
                    unit.raw!, repliesSource, repliesCompound))
              ReplyUnitRow(unit: unit.raw!, unitId: unit.id, reply: reply),
      ];

  /// أعمدة "الردود": من كل الوحدات اللي اتحملت (زي الويب) ومع شروط الدور
  List<String> get replyColumns {
    final units = [
      for (final r in repliesList)
        for (final u in r.units ?? const <Units>[])
          if (u.raw != null) u.raw!,
    ];
    return [
      for (final key in ReplyTableColumns.keysFor(ReplyTableKind.replies,
          userRole: _role))
        if (ReplyUnitsLogic.hasDataInColumn(units, key)) key,
    ];
  }

  /// زرار "رد" تحت جدول الردود: المستخدم مش صاحب الطلب
  bool get showReplyButtonInReplies => !isOwner;

  /// عمود "تم التعامل": client ولسه ما ضغطش في الجلسة دي
  bool get showDealColumn => isClient && !dealClicked;

  /// عمود "الخيارات": المستخدم مش client
  bool get showOperationsColumn => !isClient;

  void setRepliesFilters({UnitSourceFilter? source, CompoundFilter? compound}) {
    repliesSource = source ?? repliesSource;
    repliesCompound = compound ?? repliesCompound;
    selectedReplyUnitIds.clear();
    emit(ReplyUnitsChangedState());
  }

  // ---------- الردود المعلقة ----------
  bool get hasAnyPending => sentResponsesList.isNotEmpty;

  List<ReplyUnitRow> get filteredPendingRows => [
        for (final item in sentResponsesList)
          if (item.raw != null &&
              ReplyUnitsLogic.matchesFilters(
                  item.raw!, pendingSource, pendingCompound))
            ReplyUnitRow(unit: item.raw!, unitId: item.id),
      ];

  /// أعمدة المعلقة بتتحسب من الوحدات بعد الفلتر (زي الويب)
  List<String> get pendingColumns {
    final units = filteredPendingRows.map((r) => r.unit);
    return [
      for (final key in ReplyTableColumns.keysFor(ReplyTableKind.pendingReplies,
          userRole: _role))
        if (ReplyUnitsLogic.hasDataInColumn(units, key)) key,
    ];
  }

  PendingSender pendingSenderFor(Map<String, dynamic> unit) =>
      ReplyUnitsLogic.pendingSender(
        unit,
        userId: SessionCache.userId,
        requestId: requestDetailsModel?.data?.id,
        currentUserName: CacheHelper.getData(key: StorageKeys.userName)?.toString(),
        currentUserPhone: CacheHelper.getData(key: StorageKeys.userPhone)?.toString(),
      );

  /// الخانات الخاصة في المعلقة (العنوان ورقم العقار والمشروع...) بتظهر "-"
  /// إلا لو الوحدة بتاعة الوسيط أو وحدة مطور هو اللي بعتها
  bool canSeePendingCell(Map<String, dynamic> unit, String key) =>
      ReplyUnitsLogic.canSeePendingCell(
        unit,
        key,
        userId: SessionCache.userId,
        requestId: requestDetailsModel?.data?.id,
      );

  void setPendingFilters({UnitSourceFilter? source, CompoundFilter? compound}) {
    pendingSource = source ?? pendingSource;
    pendingCompound = compound ?? pendingCompound;
    emit(ReplyUnitsChangedState());
  }

  // ---------- التوصيات ----------
  List<ReplyUnitRow> get recommendedRows => [
        for (final item in recommendedList)
          if (item.raw != null) ReplyUnitRow(unit: item.raw!, unitId: item.id),
      ];

  /// أعمدة التوصيات: الصفر بيتحسب فاضي هنا زي الويب
  List<String> get recommendedColumns {
    final units = recommendedRows.map((r) => r.unit);
    return [
      for (final key in ReplyTableColumns.keysFor(
          ReplyTableKind.recommendations,
          userRole: _role))
        if (ReplyUnitsLogic.hasDataInColumn(units, key, zeroIsEmpty: true)) key,
    ];
  }

  /// الفلاتر بتظهر طالما الطلب مش finished
  bool get showRecommendationFilters => !isFinished;

  /// فلترة التوصيات في السيرفر: كل تغيير بيجيب أول صفحة من جديد
  void setRecommendedFilters({
    UnitSourceFilter? source,
    CompoundFilter? compound,
  }) {
    final newSource = source ?? recommendedSource;
    final newCompound = compound ?? recommendedCompound;
    if (newSource == recommendedSource && newCompound == recommendedCompound) {
      return;
    }
    recommendedSource = newSource;
    recommendedCompound = newCompound;
    selectedRecommendedUnitIds.clear();
    emit(ReplyUnitsChangedState());
    final requestId = requestDetailsModel?.data?.id;
    if (requestId != null) getRecommendedUnits(requestId: requestId);
  }

  // ---------- الاختيار ----------
  void toggleUnitSelection(ReplyTableKind table, int unitId, bool selected) {
    final set = table == ReplyTableKind.recommendations
        ? selectedRecommendedUnitIds
        : selectedReplyUnitIds;
    selected ? set.add(unitId) : set.remove(unitId);
    emit(ReplyUnitsChangedState());
  }

  /// "اختيار الكل" بيختار وحدات الصفوف الظاهرة بعد الفلتر بس
  void toggleAllUnits(ReplyTableKind table, bool selected) {
    final isRecommended = table == ReplyTableKind.recommendations;
    final set =
        isRecommended ? selectedRecommendedUnitIds : selectedReplyUnitIds;
    final rows = isRecommended ? recommendedRows : filteredReplyRows;
    set.clear();
    if (selected) set.addAll(rows.map((r) => r.unitId).whereType<int>());
    emit(ReplyUnitsChangedState());
  }

  bool isAllSelected(ReplyTableKind table) {
    final isRecommended = table == ReplyTableKind.recommendations;
    final rows = isRecommended ? recommendedRows : filteredReplyRows;
    final set =
        isRecommended ? selectedRecommendedUnitIds : selectedReplyUnitIds;
    return rows.isNotEmpty && set.length == rows.length;
  }

  // ---------- إرسال الرد ----------
  String _packageLimitMessage(String serviceKey) => LangKeys.packageLimitExhausted
      .tr(namedArgs: {'service': serviceKey.tr()});

  /// بيبعت الوحدات المختارة كرد (`POST request/replies`). الـ senderId من
  /// getSender().senderId — يعني اللي بعت الطلب للوسيط ده.
  Future<void> sendReply(ReplyTableKind table) async {
    final isRecommended = table == ReplyTableKind.recommendations;
    if (isSendingReply) return;
    if (isRecommended ? isRepliedFromRecommendations : isRepliedFromReplies) {
      return;
    }
    final requestId = requestDetailsModel?.data?.id;
    final brokerId = SessionCache.brokerId;
    final unitIds = (isRecommended
            ? selectedRecommendedUnitIds
            : selectedReplyUnitIds)
        .toList();
    if (requestId == null || brokerId == null) {
      emit(RequestDetailsActionErrorState(LangKeys.brokerDataNotFound.tr()));
      return;
    }
    if (unitIds.isEmpty) {
      emit(RequestDetailsActionErrorState(LangKeys.selectUnitsToReply.tr()));
      return;
    }

    isSendingReply = true;
    emit(SendReplyLoadingState());
    final result = await requestDetailsRepo!.sendRequestReply(
      requestId: requestId,
      brokerId: brokerId,
      senderId: sender?.senderId,
      unitIds: unitIds,
    );
    isSendingReply = false;
    result.fold(
      (failure) {
        emit(RequestDetailsActionErrorState(
          PackageLimit.isExhausted(failure.errMessage)
              ? _packageLimitMessage(LangKeys.serviceReplies)
              : localizeErrorMessage(failure.errMessage),
        ));
      },
      (_) {
        if (isRecommended) {
          isRepliedFromRecommendations = true;
        } else {
          isRepliedFromReplies = true;
        }
        emit(RequestDetailsActionSuccessState(
            LangKeys.replySentSuccessfully.tr()));
      },
    );
  }

  // ---------- "تم التعامل" + التقييم ----------
  /// العميل بيضغط "تم التعامل" على رد: الطلب بيتحول لـ finished وبتتفتح
  /// نافذة تقييم الوسيط اللي بعت الرد.
  Future<void> finishDeal({required int? replyBrokerId}) async {
    final data = requestDetailsModel?.data;
    final userId = SessionCache.userId;
    if (data?.id == null || userId == null || isUpdatingRequestStatus) return;
    isUpdatingRequestStatus = true;
    final result = await requestDetailsRepo!.updateRequestStatus(
      requestId: data!.id!,
      status: 'finished',
      userId: '$userId',
      unitId: '${data.id}',
    );
    isUpdatingRequestStatus = false;
    result.fold(
      (failure) => emit(RequestDetailsActionErrorState(
          localizeErrorMessage(failure.errMessage))),
      (model) {
        dealClicked = true;
        data.status = model.data?.status ?? 'finished';
        emit(UpdateRequestStatusSuccessState(model));
        if (replyBrokerId != null) emit(ShowRateBrokerState(replyBrokerId));
      },
    );
  }

  /// التقييم = متوسط الأربع بنود مقرّب لرقمين عشريين (rating.component)
  static double averageRating(List<int> ratings) {
    if (ratings.isEmpty) return 0;
    final avg = ratings.reduce((a, b) => a + b) / ratings.length;
    return (avg * 100).round() / 100;
  }

  Future<void> rateBroker({
    required int brokerId,
    required List<int> ratings,
  }) async {
    final userId = SessionCache.userId;
    if (userId == null) return;
    final result = await requestDetailsRepo!.rateBroker(
      userId: userId,
      ratedId: brokerId,
      rate: averageRating(ratings),
    );
    result.fold(
      (_) => emit(RequestDetailsActionErrorState(LangKeys.ratingFailed.tr())),
      (_) => emit(
          RequestDetailsActionSuccessState(LangKeys.ratingSubmitted.tr())),
    );
  }

  // ---------- الخيارات (للمستخدم اللي مش client) ----------
  Future<void> archiveReply(int replyId) async {
    final result =
        await requestDetailsRepo!.archiveRequestReply(replyId: replyId);
    result.fold(
      (_) => emit(
          RequestDetailsActionErrorState(LangKeys.errorArchivingReply.tr())),
      (_) {
        emit(RequestDetailsActionSuccessState(
            LangKeys.replyArchivedSuccessfully.tr()));
        final requestId = requestDetailsModel?.data?.id;
        if (requestId != null) getReplies(requestId: requestId);
      },
    );
  }

  /// "إنشاء طلب" من وحدة: بيعمل طلب جديد ويفتح شاشة إسناده
  Future<void> makeRequestFromUnit(int unitId) async {
    final brokerId = SessionCache.brokerId;
    if (brokerId == null) {
      emit(RequestDetailsActionErrorState(LangKeys.brokerDataNotFound.tr()));
      return;
    }
    final result = await requestDetailsRepo!
        .makeRequestFromUnit(unitId: unitId, brokerId: brokerId);
    result.fold(
      (_) => emit(
          RequestDetailsActionErrorState(LangKeys.errorMakingRequest.tr())),
      (newRequestId) {
        if (newRequestId == null) {
          emit(RequestDetailsActionErrorState(
              LangKeys.errorMakingRequest.tr()));
        } else {
          emit(OpenAssignForNewRequestState(newRequestId));
        }
      },
    );
  }

  // ================= Sent Responses Pagination =================
  SentResponsesModel? sentResponsesModel;
  List<SentResponseItem> sentResponsesList = [];
  int sentResponsesLimit = 10;
  int sentResponsesOffset = 0;
  int sentResponsesTotalCount = 0;
  bool sentResponsesHasMore = true;
  bool isLoadingMoreSentResponses = false;

  Future<void> getSentResponses({
    required int requestId,
    int? senderId,
    int? brokerId,
    bool isLoadMore = false,
    int? limit,
  }) async {
    final int effectiveLimit = limit ?? sentResponsesLimit;
    // الردود المعلقة بتتجاب بـ requestId و brokerId و senderId، والـ senderId
    // هو assignedBrokerSenderId لو موجود، وإلا user.id (request-pending-replies)
    final int? sender =
        senderId ?? assignedBrokerSenderId ?? SessionCache.userId;
    final int? broker = brokerId ?? SessionCache.brokerId;
    // الويب ما بيبعتش الطلب لو أي واحد من التلاتة ناقص
    if (sender == null || broker == null) return;

    if (isLoadMore) {
      if (isLoadingMoreSentResponses || !sentResponsesHasMore) return;
      isLoadingMoreSentResponses = true;
      emit(GetSentResponsesLoadMoreLoadingState());
    } else {
      // fresh load / reset pagination
      sentResponsesOffset = 0;
      sentResponsesHasMore = true;
      sentResponsesList = [];
      sentResponsesTotalCount = 0;
      emit(GetSentResponsesLoadingState());
    }

    final result = await requestDetailsRepo!.getSentResponses(
      requestId: requestId,
      senderId: sender,
      brokerId: broker,
      limit: effectiveLimit,
      offset: sentResponsesOffset,
    );

    result.fold(
      (failure) {
        isLoadingMoreSentResponses = false;
        if (isLoadMore) {
          emit(GetSentResponsesLoadMoreErrorState(failure.errMessage));
        } else {
          emit(GetSentResponsesErrorState(failure.errMessage));
        }
      },
      (data) {
        sentResponsesModel = data;
        final newItems = data.data ?? [];
        sentResponsesTotalCount =
            data.count ?? data.totalCount ?? newItems.length;

        if (isLoadMore) {
          sentResponsesList.addAll(newItems);
          sentResponsesOffset += newItems.length;
        } else {
          sentResponsesList = newItems;
          sentResponsesOffset = newItems.length;
        }

        // hasMore if offset < totalCount and last fetch was full page
        if (sentResponsesTotalCount > 0) {
          sentResponsesHasMore = sentResponsesOffset < sentResponsesTotalCount;
        } else {
          sentResponsesHasMore = newItems.length >= effectiveLimit;
        }

        isLoadingMoreSentResponses = false;
        if (isLoadMore) {
          emit(GetSentResponsesLoadMoreSuccessState(data));
        } else {
          emit(GetSentResponsesSuccessState(data));
        }
      },
    );
  }

  Future<void> loadMoreSentResponses({
    required int requestId,
    int? senderId,
    int? brokerId,
  }) async {
    await getSentResponses(
      requestId: requestId,
      senderId: senderId,
      brokerId: brokerId,
      isLoadMore: true,
    );
  }

  Future<void> refreshSentResponses({
    required int requestId,
    int? senderId,
    int? brokerId,
  }) async {
    await getSentResponses(
      requestId: requestId,
      senderId: senderId,
      brokerId: brokerId,
      isLoadMore: false,
    );
  }

  // ================= Replies (request/replies) Pagination - نفس الطريقة =================
  RepliesModel? repliesModel;
  List<ReplyData> repliesList = [];
  List<Units> repliesUnitsFlat = [];
  int repliesLimit = 10;
  int repliesOffset = 0;
  int repliesTotalCount = 0;
  bool repliesHasMore = true;
  bool isLoadingMoreReplies = false;

  Future<void> getReplies({
    required int requestId,
    int? brokerId,
    int? senderId,
    bool isLoadMore = false,
    int? limit,
  }) async {
    final int effectiveLimit = limit ?? repliesLimit;
    // request-replies: الوسيط بيشوف ردوده هو بس (فلتر brokerId = user.brokerId)،
    // والعميل أو صاحب الطلب بيشوف كل الردود من غير فلتر.
    final int? broker = isBroker ? (brokerId ?? SessionCache.brokerId) : null;
    final int? sender = senderId;

    if (isLoadMore) {
      if (isLoadingMoreReplies || !repliesHasMore) return;
      isLoadingMoreReplies = true;
      emit(GetRepliesLoadMoreLoadingState());
    } else {
      repliesOffset = 0;
      repliesHasMore = true;
      repliesList = [];
      repliesUnitsFlat = [];
      repliesTotalCount = 0;
      emit(GetRepliesLoadingState());
    }

    final result = await requestDetailsRepo!.getReplies(
      requestId: requestId,
      brokerId: broker,
      senderId: sender,
      limit: effectiveLimit,
      offset: repliesOffset,
    );

    result.fold(
      (failure) {
        isLoadingMoreReplies = false;
        if (isLoadMore) {
          emit(GetRepliesLoadMoreErrorState(failure.errMessage));
        } else {
          emit(GetRepliesErrorState(failure.errMessage));
        }
      },
      (data) {
        repliesModel = data;
        final newItems = data.data ?? [];
        repliesTotalCount = data.count ?? newItems.length;

        if (isLoadMore) {
          repliesList.addAll(newItems);
          repliesOffset += newItems.length;
        } else {
          repliesList = newItems;
          repliesOffset = newItems.length;
        }

        repliesUnitsFlat = repliesList
            .expand((e) => e.units ?? <Units>[])
            .toList();

        if (repliesTotalCount > 0) {
          repliesHasMore = repliesOffset < repliesTotalCount;
        } else {
          repliesHasMore = newItems.length >= effectiveLimit;
        }

        isLoadingMoreReplies = false;
        if (isLoadMore) {
          emit(GetRepliesLoadMoreSuccessState(data));
        } else {
          emit(GetRepliesSuccessState(data));
        }
      },
    );
  }

  Future<void> loadMoreReplies({required int requestId, int? brokerId}) async {
    await getReplies(
      requestId: requestId,
      brokerId: brokerId,
      isLoadMore: true,
    );
  }

  Future<void> refreshReplies({required int requestId, int? brokerId}) async {
    await getReplies(
      requestId: requestId,
      brokerId: brokerId,
      isLoadMore: false,
    );
  }

  // ================= Recommended (requests/recommend/units) Pagination - نفس الطريقة =================
  RecommendedModel? recommendedModel;
  List<RecommendedData> recommendedList = [];
  int recommendedLimit = 10;
  int recommendedOffset = 0;
  int recommendedTotalCount = 0;
  bool recommendedHasMore = true;
  bool isLoadingMoreRecommended = false;

  Future<void> getRecommendedUnits({
    required int requestId,
    int? brokerId,
    bool isLoadMore = false,
    int? limit,
  }) async {
    final int effectiveLimit = limit ?? recommendedLimit;
    // brokerId بتاع الوسيط الحالي في الـ path. من غيره مفيش توصيات نجيبها
    // (قبل كده كان بيبعت 1 كـ fallback فيجيب توصيات وسيط تاني).
    final int? broker = brokerId ?? SessionCache.brokerId;
    if (broker == null) return;

    if (isLoadMore) {
      if (isLoadingMoreRecommended || !recommendedHasMore) return;
      isLoadingMoreRecommended = true;
      emit(GetRecommendedLoadMoreLoadingState());
    } else {
      recommendedOffset = 0;
      recommendedHasMore = true;
      recommendedList = [];
      recommendedTotalCount = 0;
      emit(GetRecommendedLoadingState());
    }

    final result = await requestDetailsRepo!.getRecommendedUnits(
      requestId: requestId,
      brokerId: broker,
      limit: effectiveLimit,
      offset: recommendedOffset,
      // فلترة المصدر والكمبوند في السيرفر
      source: recommendedSource.apiValue,
      compoundScope: recommendedCompound.apiValue,
    );

    result.fold(
      (failure) {
        isLoadingMoreRecommended = false;
        // توصيات المطورين بتترفض لما عمليات الباقة تخلص: نفضّي القائمة ونقول ليه
        if (PackageLimit.isExhausted(failure.errMessage)) {
          recommendedList = [];
          recommendedTotalCount = 0;
          recommendedHasMore = false;
          emit(GetRecommendedErrorState(_packageLimitMessage(
              LangKeys.serviceDeveloperRecommendations)));
          return;
        }
        if (isLoadMore) {
          emit(GetRecommendedLoadMoreErrorState(failure.errMessage));
        } else {
          emit(GetRecommendedErrorState(failure.errMessage));
        }
      },
      (data) {
        recommendedModel = data;
        final newItems = data.data ?? [];
        recommendedTotalCount = data.count ?? newItems.length;

        if (isLoadMore) {
          recommendedList.addAll(newItems);
          recommendedOffset += newItems.length;
        } else {
          recommendedList = newItems;
          recommendedOffset = newItems.length;
        }

        if (recommendedTotalCount > 0) {
          recommendedHasMore = recommendedOffset < recommendedTotalCount;
        } else {
          recommendedHasMore = newItems.length >= effectiveLimit;
        }

        isLoadingMoreRecommended = false;
        if (isLoadMore) {
          emit(GetRecommendedLoadMoreSuccessState(data));
        } else {
          emit(GetRecommendedSuccessState(data));
        }
      },
    );
  }

  Future<void> loadMoreRecommended({
    required int requestId,
    int? brokerId,
  }) async {
    await getRecommendedUnits(
      requestId: requestId,
      brokerId: brokerId,
      isLoadMore: true,
    );
  }

  Future<void> refreshRecommended({
    required int requestId,
    int? brokerId,
  }) async {
    await getRecommendedUnits(
      requestId: requestId,
      brokerId: brokerId,
      isLoadMore: false,
    );
  }
}

/// المرسل اللي بيتعرض في كارت الاسم والتليفون في رأس صفحة الطلب
class RequestSender {
  const RequestSender({this.name, this.phone, this.role, this.senderId});

  final String? name;
  final String? phone;
  final String? role;

  /// `senderId` بتاع عنصر الإسناد — بيتبعت مع الرد من تاب التوصيات.
  /// `null` لما المرسل هو صاحب الطلب نفسه (مش عنصر إسناد).
  final int? senderId;
}

/// صف واحد في جداول الردود/المعلقة/التوصيات: وحدة + الرد اللي هي جواه
class ReplyUnitRow {
  const ReplyUnitRow({required this.unit, this.unitId, this.reply});

  /// الـjson الخام للوحدة
  final Map<String, dynamic> unit;
  final int? unitId;

  /// الرد (في تاب "الردود" بس): اسم وتليفون الوسيط، userId، id الرد
  final ReplyData? reply;
}

/// تابات شاشة الطلب بنفس ترتيب الويب
enum RequestDetailsTab { overview, recommendations, history, replies, pendingReplies }
