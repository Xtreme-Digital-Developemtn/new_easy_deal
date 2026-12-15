import 'package:easy_localization/easy_localization.dart';

import '../../../../core/utils/app_consts/session_cache.dart';
import '../../../../main_imports.dart';
import '../../data/models/request_history_model.dart';
import 'reply_actions.dart';
import 'reply_tables.dart';
import 'request_details_base.dart';
import 'request_details_states.dart';
import 'request_details_types.dart';
import 'request_permissions.dart';
import 'request_status_actions.dart';
import 'request_unit_lists.dart';

export 'request_details_types.dart';

/// كيوبت شاشة تفاصيل الطلب: تحميل الطلب، التابات، السجل، والحفظ في العقارات
/// المباشرة. باقي المنطق متقسّم على الـmixins.
class RequestDetailsCubit extends RequestDetailsBase
    with
        RequestPermissions,
        RequestUnitLists,
        ReplyTables,
        RequestStatusActions,
        ReplyActions {
  RequestDetailsCubit(super.requestDetailsRepo);

  static RequestDetailsCubit get(BuildContext context) =>
      BlocProvider.of(context);

  static double averageRating(List<int> ratings) =>
      RequestStatusActions.averageRating(ratings);

  // ================= تحميل الطلب =================
  Future<void> requestDetails({required int requestId}) async {
    if (state is GetRequestDetailsLoadingState) return;
    emit(GetRequestDetailsLoadingState());
    final result = await requestDetailsRepo.requestDetails(
      requestId: requestId,
    );
    result.fold(
      (failure) => emit(GetRequestDetailsErrorState(failure.errMessage)),
      (data) {
        requestDetailsModel = data;
        // لو التاب المختار مبقاش ظاهر (اتغير نوع الطلب/الدور) نرجع لنظرة عامة
        selectedTab = displayedTab;
        emit(GetRequestDetailsSuccessState(data));
        loadVisibleTabsData(requestId: requestId);
      },
    );
  }

  // ================= حفظ في العقارات المباشرة =================
  bool isMakingUnit = false;

  Future<void> makeUnit({required int requestId}) async {
    if (isMakingUnit) return;
    final brokerId = SessionCache.brokerId;
    if (brokerId == null) {
      emit(MakeUnitErrorState(LangKeys.brokerDataNotFound.tr()));
      return;
    }

    isMakingUnit = true;
    emit(MakeUnitLoadingState());
    final result = await requestDetailsRepo.makeUnit(
      requestId: requestId,
      brokerId: brokerId,
    );
    isMakingUnit = false;
    result.fold((failure) => emit(MakeUnitErrorState(failure.errMessage)), (
      data,
    ) {
      emit(MakeUnitSuccessState(data));
      // ريفرش للطلب بعد الحفظ عشان البيانات والتابات تتحدث
      requestDetails(requestId: requestId);
    });
  }

  // ================= التابات =================
  RequestDetailsTab selectedTab = RequestDetailsTab.overview;

  /// شروط ظهور التابات (render-request.component.html):
  /// - نظرة عامة: دايماً. (تاب السجل اتشال من العرض)
  /// - توصيات الوحدات: canReply و مش isSellType و isBroker.
  /// - الردود المستلمة: مش isSellType.
  /// - الردود المرسلة (المعلقة): isBroker و مش isSellType.
  bool get showRecommendationsTab => canReply && !isSellType && isBroker;
  bool get showRepliesTab => !isSellType;
  bool get showPendingRepliesTab => isBroker && !isSellType;

  List<RequestDetailsTab> get visibleTabs => [
    RequestDetailsTab.overview,
    if (showRecommendationsTab) RequestDetailsTab.recommendations,
    if (showRepliesTab) RequestDetailsTab.replies,
    if (showPendingRepliesTab) RequestDetailsTab.pendingReplies,
  ];

  /// التاب اللي محتواه بيتعرض فعلاً: المختار لو ظاهر للمستخدم ده، وإلا نظرة
  /// عامة
  RequestDetailsTab get displayedTab => visibleTabs.contains(selectedTab)
      ? selectedTab
      : RequestDetailsTab.overview;

  void changeTab(RequestDetailsTab tab) {
    selectedTab = tab;
    selectedTab = displayedTab;
    emit(RequestDetailsChangeTabState());
    final requestId = requestDetailsModel?.data?.id;
    if (selectedTab == RequestDetailsTab.history &&
        requestId != null &&
        requestHistory == null &&
        !isLoadingHistory) {
      getRequestHistory(requestId: requestId);
    }
  }

  /// بيجيب بيانات التابات الظاهرة بس (نفس شروط ظهورها في الويب)، عشان ما
  /// نبعتش طلبات لتابات مخفية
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
    final result = await requestDetailsRepo.getRequestHistory(
      requestId: requestId,
    );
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
    if (!isBroker || isOwner) return items;
    return items.where((e) => e.status != 'Assign').toList();
  }

  /// شريط "عدد الردود" فوق السجل: للوسيط بس، والعدد مجموع numberOfReplies
  /// في كل أحداث السجل.
  int get historyRepliesCount =>
      (requestHistory ?? const <RequestHistoryItem>[]).fold(
        0,
        (sum, e) => sum + (e.numberOfReplies ?? 0),
      );
}
