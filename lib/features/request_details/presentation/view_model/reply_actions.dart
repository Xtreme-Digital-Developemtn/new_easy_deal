import 'package:easy_localization/easy_localization.dart';

import '../../../../core/errors/error_messages.dart';
import '../../../../core/utils/app_consts/session_cache.dart';
import '../../../../lang/lang_keys.dart';
import '../../data/config/package_limit.dart';
import '../../data/config/reply_table_columns.dart';
import 'reply_tables.dart';
import 'request_details_states.dart';

/// الرد على الطلب بوحدات مختارة، وخيارات صفوف الردود (أرشفة / إنشاء طلب).
mixin ReplyActions on ReplyTables {
  /// بعد نجاح الرد الزرار بيتقفل (isReplied في الويب) — لكل تاب لوحده
  bool isRepliedFromReplies = false;
  bool isRepliedFromRecommendations = false;
  bool isSendingReply = false;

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
    final unitIds = visibleSelectedIdsOf(table).toList();
    if (requestId == null || brokerId == null) {
      emitActionError(LangKeys.brokerDataNotFound.tr());
      return;
    }
    if (unitIds.isEmpty) {
      emitActionError(LangKeys.selectUnitsToReply.tr());
      return;
    }

    isSendingReply = true;
    emit(SendReplyLoadingState());
    final result = await requestDetailsRepo.sendRequestReply(
      requestId: requestId,
      brokerId: brokerId,
      senderId: sender?.senderId,
      unitIds: unitIds,
    );
    isSendingReply = false;
    result.fold(
      (failure) => emitActionError(
        PackageLimit.isExhausted(failure.errMessage)
            ? packageLimitMessage(LangKeys.serviceReplies)
            : localizeErrorMessage(failure.errMessage),
      ),
      (_) {
        if (isRecommended) {
          isRepliedFromRecommendations = true;
        } else {
          isRepliedFromReplies = true;
        }
        emitActionSuccess(LangKeys.replySentSuccessfully.tr());
      },
    );
  }

  Future<void> archiveReply(int replyId) async {
    final result = await requestDetailsRepo.archiveRequestReply(
      replyId: replyId,
    );
    result.fold((_) => emitActionError(LangKeys.errorArchivingReply.tr()), (_) {
      emitActionSuccess(LangKeys.replyArchivedSuccessfully.tr());
      final requestId = requestDetailsModel?.data?.id;
      if (requestId != null) getReplies(requestId: requestId);
    });
  }

  /// "إنشاء طلب" من وحدة: بيعمل طلب جديد ويفتح شاشة إسناده
  Future<void> makeRequestFromUnit(int unitId) async {
    final brokerId = SessionCache.brokerId;
    if (brokerId == null) {
      emitActionError(LangKeys.brokerDataNotFound.tr());
      return;
    }
    final result = await requestDetailsRepo.makeRequestFromUnit(
      unitId: unitId,
      brokerId: brokerId,
    );
    result.fold(
      (_) => emitActionError(LangKeys.errorMakingRequest.tr()),
      (newRequestId) => newRequestId == null
          ? emitActionError(LangKeys.errorMakingRequest.tr())
          : emit(OpenAssignForNewRequestState(newRequestId)),
    );
  }
}
