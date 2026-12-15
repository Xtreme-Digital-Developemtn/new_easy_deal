import 'package:easy_localization/easy_localization.dart';

import '../../../../core/utils/app_consts/session_cache.dart';
import '../../../../lang/lang_keys.dart';
import '../../data/config/package_limit.dart';
import '../../data/models/recommended_model.dart';
import '../../data/models/replies_model.dart';
import '../../data/models/sent_responses_model.dart';
import 'paged_list.dart';
import 'request_details_states.dart';
import 'request_permissions.dart';

/// تحميل قوايم التابات: الردود المستلمة، الردود المعلقة، وتوصيات الوحدات.
/// كل قايمة بتتجاب كلها صفحة ورا صفحة عن طريق [PagedList].
mixin RequestUnitLists on RequestPermissions {
  final _replies = PagedList<ReplyData>(idOf: (reply) => reply.id);
  final _sentResponses = PagedList<SentResponseItem>(idOf: (item) => item.id);
  final _recommended = PagedList<RecommendedData>(idOf: (item) => item.id);

  // ================= الردود (request/replies) =================
  List<ReplyData> get repliesList => _replies.items;
  set repliesList(List<ReplyData> value) => _replies.items = value;
  int get repliesTotalCount => _replies.totalCount;
  set repliesTotalCount(int value) => _replies.totalCount = value;
  bool get repliesHasMore => _replies.hasMore;
  bool get isLoadingMoreReplies => _replies.isLoadingMore;
  bool get hasAnyReplies => repliesList.isNotEmpty;

  /// كارت "عدد الردود": `numberOfReplies`، ولو مفيش قيمة والمستخدم client
  /// إجمالي عدد الردود من قائمة الردود، وفي غير كده 0.
  int get repliesCountForCard {
    final fromRequest = parseId(requestDetailsModel?.data?.numberOfReplies);
    if (fromRequest != null && fromRequest != 0) return fromRequest;
    return isClient ? repliesTotalCount : 0;
  }

  Future<void> getReplies({required int requestId}) {
    // request-replies: الوسيط بيشوف ردوده هو بس (فلتر brokerId = user.brokerId)،
    // والعميل أو صاحب الطلب بيشوف كل الردود من غير فلتر.
    final brokerId = isBroker ? SessionCache.brokerId : null;

    return _replies.loadAll<RepliesModel>(
      fetch: (limit, offset) => requestDetailsRepo.getReplies(
        requestId: requestId,
        brokerId: brokerId,
        limit: limit,
        offset: offset,
      ),
      itemsOf: (page) => page.data,
      totalOf: (page) => page.count,
      isCancelled: () => isClosed,
      onStart: () => emit(GetRepliesLoadingState()),
      onPage: (page, isFirstPage) => emit(
        isFirstPage
            ? GetRepliesSuccessState(page)
            : GetRepliesLoadMoreSuccessState(page),
      ),
      onError: (error, isFirstPage) => emit(
        isFirstPage
            ? GetRepliesErrorState(error)
            : GetRepliesLoadMoreErrorState(error),
      ),
    );
  }

  // ================= الردود المعلقة (unit/list-sent-unit-requests) ==========
  List<SentResponseItem> get sentResponsesList => _sentResponses.items;
  int get sentResponsesTotalCount => _sentResponses.totalCount;
  bool get sentResponsesHasMore => _sentResponses.hasMore;
  bool get isLoadingMoreSentResponses => _sentResponses.isLoadingMore;
  bool get hasAnyPending => sentResponsesList.isNotEmpty;

  Future<void> getSentResponses({required int requestId}) async {
    // الردود المعلقة بتتجاب بـ requestId و brokerId و senderId، والـ senderId
    // هو assignedBrokerSenderId لو موجود، وإلا user.id (request-pending-replies)
    final senderId = assignedBrokerSenderId ?? SessionCache.userId;
    final brokerId = SessionCache.brokerId;
    // الويب ما بيبعتش الطلب لو أي واحد من التلاتة ناقص
    if (senderId == null || brokerId == null) return;

    await _sentResponses.loadAll<SentResponsesModel>(
      fetch: (limit, offset) => requestDetailsRepo.getSentResponses(
        requestId: requestId,
        senderId: senderId,
        brokerId: brokerId,
        limit: limit,
        offset: offset,
      ),
      itemsOf: (page) => page.data,
      totalOf: (page) => page.count ?? page.totalCount,
      isCancelled: () => isClosed,
      onStart: () => emit(GetSentResponsesLoadingState()),
      onPage: (page, isFirstPage) => emit(
        isFirstPage
            ? GetSentResponsesSuccessState(page)
            : GetSentResponsesLoadMoreSuccessState(page),
      ),
      onError: (error, isFirstPage) => emit(
        isFirstPage
            ? GetSentResponsesErrorState(error)
            : GetSentResponsesLoadMoreErrorState(error),
      ),
    );
  }

  // ================= التوصيات (requests/recommend/units) =================
  List<RecommendedData> get recommendedList => _recommended.items;
  set recommendedList(List<RecommendedData> value) =>
      _recommended.items = value;
  int get recommendedTotalCount => _recommended.totalCount;
  bool get recommendedHasMore => _recommended.hasMore;
  bool get isLoadingMoreRecommended => _recommended.isLoadingMore;

  /// الويب بيعرض نفس الوحدات بس مقسّمة على صفحات. من غير فلاتر: كل التوصيات
  /// في جدول واحد.
  Future<void> getRecommendedUnits({required int requestId}) async {
    // brokerId بتاع الوسيط الحالي في الـ path. من غيره مفيش توصيات نجيبها
    // (قبل كده كان بيبعت 1 كـ fallback فيجيب توصيات وسيط تاني).
    final brokerId = SessionCache.brokerId;
    if (brokerId == null) return;

    await _recommended.loadAll<RecommendedModel>(
      fetch: (limit, offset) => requestDetailsRepo.getRecommendedUnits(
        requestId: requestId,
        brokerId: brokerId,
        limit: limit,
        offset: offset,
      ),
      itemsOf: (page) => page.data,
      totalOf: (page) => page.count,
      isCancelled: () => isClosed,
      onStart: () => emit(GetRecommendedLoadingState()),
      onPage: (page, isFirstPage) => emit(
        isFirstPage
            ? GetRecommendedSuccessState(page)
            : GetRecommendedLoadMoreSuccessState(page),
      ),
      onError: _onRecommendedError,
    );
  }

  void _onRecommendedError(String error, bool isFirstPage) {
    // توصيات المطورين بتترفض لما عمليات الباقة تخلص: نفضّي القائمة ونقول ليه
    if (PackageLimit.isExhausted(error)) {
      _recommended.clear();
      emit(
        GetRecommendedErrorState(
          packageLimitMessage(LangKeys.serviceDeveloperRecommendations),
        ),
      );
      return;
    }
    emit(
      isFirstPage
          ? GetRecommendedErrorState(error)
          : GetRecommendedLoadMoreErrorState(error),
    );
  }

  /// رسالة "استنفدت عمليات الباقة" لخدمة معينة
  String packageLimitMessage(String serviceKey) => LangKeys
      .packageLimitExhausted
      .tr(namedArgs: {'service': serviceKey.tr()});
}
