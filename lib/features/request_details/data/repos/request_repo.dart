import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../models/make_unit_model.dart';
import '../models/recommended_model.dart';
import '../models/replies_model.dart';
import '../models/request_details_model.dart';
import '../models/sent_responses_model.dart';
import '../models/request_history_model.dart';
import '../models/update_status_model.dart';

abstract class RequestDetailsRepo {
  Future<Either<Failure, RequestDetailsModel>> requestDetails({
    required int requestId,
  });
  Future<Either<Failure, UpdateStatusModel>> updateRequestStatus({
    required int requestId,
    required String status,
    required String userId,
    required String unitId,
  });
  Future<Either<Failure, SentResponsesModel>> getSentResponses({
    required int requestId,
    int? senderId,
    int? brokerId,
    int limit = 10,
    int offset = 0,
    String sort = 'desc',
    String sortBy = 'id',
  });
  Future<Either<Failure, RepliesModel>> getReplies({
    required int requestId,
    int? brokerId,
    int? senderId,
    int limit = 10,
    int offset = 0,
    String sort = 'desc',
    String sortBy = 'id',
  });

  /// حفظ الطلب في العقارات المباشرة
  /// POST requests/make-unit/{requestId}/{brokerId}
  Future<Either<Failure, MakeUnitModel>> makeUnit({
    required int requestId,
    required int brokerId,
  });

  Future<Either<Failure, RecommendedModel>> getRecommendedUnits({
    required int requestId,
    required int brokerId,
    int limit = 10,
    int offset = 0,
    String sort = 'desc',
    String sortBy = 'id',
    String? source,
    String? compoundScope,
  });

  /// سجل الطلب — `GET requests/history/{requestId}`
  Future<Either<Failure, List<RequestHistoryItem>>> getRequestHistory({
    required int requestId,
  });

  /// إرسال وحدات كرد على الطلب — `POST request/replies`
  /// body: `{ brokerId, requestId, unitIds, senderId }`. بترجع رسالة السيرفر.
  Future<Either<Failure, String?>> sendRequestReply({
    required int requestId,
    required int brokerId,
    required int? senderId,
    required List<int> unitIds,
  });

  /// تقييم الوسيط بعد "تم التعامل" — `PUT users/{userId}/rate`
  Future<Either<Failure, String?>> rateBroker({
    required int userId,
    required int ratedId,
    required double rate,
  });

  /// أرشفة رد — `POST request/replies/archive-request-reply/{replyId}`
  Future<Either<Failure, String?>> archiveRequestReply({required int replyId});

  /// عمل طلب من وحدة — `POST unit/make-request/{unitId}/{brokerId}`.
  /// بترجع id الطلب الجديد عشان شاشة الإسناد.
  Future<Either<Failure, int?>> makeRequestFromUnit({
    required int unitId,
    required int brokerId,
  });
}
