import 'package:easy_localization/easy_localization.dart';

import '../../../../core/errors/error_messages.dart';
import '../../../../core/utils/app_consts/session_cache.dart';
import '../../../../lang/lang_keys.dart';
import 'request_details_states.dart';
import 'request_permissions.dart';

/// تغيير حالة الطلب، و"تم التعامل" وتقييم الوسيط بعده.
mixin RequestStatusActions on RequestPermissions {
  bool isUpdatingRequestStatus = false;

  /// "تم التعامل" بيختفي بعد ما العميل يضغطه في الجلسة دي
  bool dealClicked = false;

  /// عمود "تم التعامل": client ولسه ما ضغطش في الجلسة دي
  bool get showDealColumn => isClient && !dealClicked;

  Future<void> updateRequestStatus({
    required int requestId,
    required String status,
    required String userId,
    required String unitId,
  }) async {
    if (isUpdatingRequestStatus) return;
    isUpdatingRequestStatus = true;
    emit(UpdateRequestStatusLoadingState());

    final result = await requestDetailsRepo.updateRequestStatus(
      requestId: requestId,
      status: status,
      userId: userId,
      unitId: unitId,
    );
    isUpdatingRequestStatus = false;
    result.fold(
      (failure) => emit(UpdateRequestStatusErrorState(failure.errMessage)),
      (model) {
        requestDetailsModel?.data?.status = model.data?.status ?? status;
        emit(UpdateRequestStatusSuccessState(model));
      },
    );
  }

  /// العميل بيضغط "تم التعامل" على رد: الطلب بيتحول لـ finished وبتتفتح
  /// نافذة تقييم الوسيط اللي بعت الرد.
  Future<void> finishDeal({required int? replyBrokerId}) async {
    final data = requestDetailsModel?.data;
    final requestId = data?.id;
    final userId = SessionCache.userId;
    if (requestId == null || userId == null || isUpdatingRequestStatus) return;
    isUpdatingRequestStatus = true;

    final result = await requestDetailsRepo.updateRequestStatus(
      requestId: requestId,
      status: 'finished',
      userId: '$userId',
      unitId: '$requestId',
    );
    isUpdatingRequestStatus = false;
    result.fold(
      (failure) => emitActionError(localizeErrorMessage(failure.errMessage)),
      (model) {
        dealClicked = true;
        data?.status = model.data?.status ?? 'finished';
        emit(UpdateRequestStatusSuccessState(model));
        if (replyBrokerId != null) emit(ShowRateBrokerState(replyBrokerId));
      },
    );
  }

  /// التقييم = متوسط البنود مقرّب لرقمين عشريين (rating.component)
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
    final result = await requestDetailsRepo.rateBroker(
      userId: userId,
      ratedId: brokerId,
      rate: averageRating(ratings),
    );
    result.fold(
      (_) => emitActionError(LangKeys.ratingFailed.tr()),
      (_) => emitActionSuccess(LangKeys.ratingSubmitted.tr()),
    );
  }
}
