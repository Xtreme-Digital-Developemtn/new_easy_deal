import 'package:easy_localization/easy_localization.dart';
import '../../data/models/replies_model.dart';
import '../../data/models/request_details_model.dart';
import '../../data/models/sent_responses_model.dart';
import '../../data/models/make_unit_model.dart';
import '../../data/models/recommended_model.dart';
import '../../data/models/update_status_model.dart';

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
        emit(GetRequestDetailsSuccessState(data));
        // Auto load all lists on page open (without button) - نفس الطريقة
        getReplies(requestId: requestId);
        getSentResponses(requestId: requestId);
        // طلبات البيع مفيهاش تاب توصيات فمش محتاجين نجيبها
        if (!isSellRequest) {
          getRecommendedUnits(requestId: requestId);
        } else if (selectedIndex == 3) {
          // لو التاب المختار كان توصيات ومبقاش موجود نرجع لنظرة عامة
          changeTab(0);
        }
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

  /// طلبات البيع مفيهاش توصيات ولا تعيين لوسيط، فبنخفيهم من صفحة التفاصيل
  bool get isSellRequest =>
      requestDetailsModel?.data?.type?.trim().toLowerCase() == 'sell';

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

  /// الزرار بيظهر بس لو نوع الطلب بيع أو إيجار والمستخدم صاحب الطلب role = client
  bool get canMakeUnit {
    final data = requestDetailsModel?.data;
    final type = data?.type?.trim().toLowerCase();
    final role = data?.user?.role?.trim().toLowerCase();
    final isSellOrRentOut = type == 'sell' || type == 'rent_out';
    return isSellOrRentOut && role == 'client';
  }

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

  int selectedIndex = 0;

  void changeTab(int index) {
    selectedIndex = index;
    emit(RequestDetailsChangeTabState());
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
    final int? cachedSender = _parseId(
      CacheHelper.getData(key: StorageKeys.userId),
    );
    final int? cachedBroker = _parseId(
      CacheHelper.getData(key: StorageKeys.brokerId),
    );
    final int? sender = senderId ?? cachedSender;
    final int? broker = brokerId ?? cachedBroker;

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
    final int? cachedBroker = _parseId(
      CacheHelper.getData(key: StorageKeys.brokerId),
    );
    final int? cachedSender = _parseId(
      CacheHelper.getData(key: StorageKeys.userId),
    );
    final int? broker = brokerId ?? cachedBroker;
    final int? sender = senderId ?? cachedSender;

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
    final int? cachedBroker = _parseId(
      CacheHelper.getData(key: StorageKeys.brokerId),
    );
    // brokerId من الـ URL path - لو مش موجود نستخدم الـ cached أو 1 كـ fallback للـ example 1205/1
    final int broker = brokerId ?? cachedBroker ?? 1;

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
    );

    result.fold(
      (failure) {
        isLoadingMoreRecommended = false;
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
  const RequestSender({this.name, this.phone, this.role});

  final String? name;
  final String? phone;
  final String? role;
}
