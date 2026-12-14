import 'package:easy_localization/easy_localization.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_deal/features/request_details/data/repos/request_repo.dart';
import '../../../../main_imports.dart';
import '../models/make_unit_model.dart';
import '../models/recommended_model.dart';
import '../models/replies_model.dart';
import '../models/request_details_model.dart';
import '../models/sent_responses_model.dart';
import '../models/request_history_model.dart';
import '../models/update_status_model.dart';

class RequestDetailsRepoImpl implements RequestDetailsRepo {
  final ApiService? apiService;

  RequestDetailsRepoImpl(this.apiService);

  @override
  Future<Either<Failure, RequestDetailsModel>> requestDetails({
    required int requestId,
  })
  async {
    try {
      var response = await apiService!.getData(
        endPoint: "${EndPoints.requests}/$requestId",
      );
      try {
        return right(RequestDetailsModel.fromJson(response.data));
      } catch (e, stack) {
        // لو الريسبونس وصل 200 والغلط هنا، يبقى مشكلة parsing مش شبكة
        debugPrint('🧩 [PARSE ERROR] requestDetails: $e');
        debugPrintStack(stackTrace: stack);
        return left(ServerFailure(LangKeys.cannotReadRequestData.tr()));
      }
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, UpdateStatusModel>> updateRequestStatus({
    required int requestId,
    required String status,
    required String userId,
    required String unitId,
  })
  async {
    try {
      var response = await apiService!.postData(
        endPoint: '${EndPoints.updateRequestStatus}/$requestId',
        data: {'status': status, 'unitId': unitId, 'userId': userId},
      );
      UpdateStatusModel result = UpdateStatusModel.fromJson(response.data);
      return right(result);
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, SentResponsesModel>> getSentResponses({
    required int requestId,
    int? senderId,
    int? brokerId,
    int limit = 10,
    int offset = 0,
    String sort = 'desc',
    String sortBy = 'id',
  })
  async {
    try {
      final Map<String, dynamic> query = {
        'limit': limit,
        'offset': offset,
        'sort': sort,
        'sortBy': sortBy,
        'requestId': requestId,
      };
      if (senderId != null && senderId != 0) query['senderId'] = senderId;
      if (brokerId != null && brokerId != 0) query['brokerId'] = brokerId;

      var response = await apiService!.getData(
        endPoint: EndPoints.sentResponses,
        query: query,
      );
      SentResponsesModel result = SentResponsesModel.fromJson(response.data);
      return right(result);
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, RepliesModel>> getReplies({
    required int requestId,
    int? brokerId,
    int? senderId,
    int limit = 10,
    int offset = 0,
    String sort = 'desc',
    String sortBy = 'id',
  })
  async {
    try {
      final Map<String, dynamic> query = {
        'limit': limit,
        'offset': offset,
        'sort': sort,
        'sortBy': sortBy,
        'requestId': requestId,
      };
      if (brokerId != null && brokerId != 0) query['brokerId'] = brokerId;
      if (senderId != null && senderId != 0) query['senderId'] = senderId;

      var response = await apiService!.getData(
        endPoint: EndPoints.requestReplies,
        query: query,
      );
      RepliesModel result = RepliesModel.fromJson(response.data);
      return right(result);
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, RecommendedModel>> getRecommendedUnits({
    required int requestId,
    required int brokerId,
    int limit = 10,
    int offset = 0,
    String sort = 'desc',
    String sortBy = 'id',
    String? source,
    String? compoundScope,
  })
  async {
    try {
      final query = <String, dynamic>{
        'limit': limit,
        'offset': offset,
        'sort': sort,
        'sortBy': sortBy,
        // فلترة التوصيات بتتم في السيرفر (request.service.ts في الويب)
        if (source != null) 'source': source,
        if (compoundScope != null) 'compoundScope': compoundScope,
      };
      var response = await apiService!.getData(
        endPoint: '${EndPoints.recommendUnits}/$requestId/$brokerId',
        query: query,
      );
      RecommendedModel result = RecommendedModel.fromJson(response.data);
      return right(result);
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, MakeUnitModel>> makeUnit({
    required int requestId,
    required int brokerId,
  })
  async {
    try {
      var response = await apiService!.postData(
        endPoint: '${EndPoints.makeUnit}/$requestId/$brokerId',
      );
      MakeUnitModel result = MakeUnitModel.fromJson(response.data);
      return right(result);
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<RequestHistoryItem>>> getRequestHistory({
    required int requestId,
  }) async {
    try {
      final response = await apiService!.getData(
        endPoint: '${EndPoints.requests}/history/$requestId',
      );
      return right(RequestHistoryItem.listFromResponse(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }

  /// رسالة السيرفر لو موجودة
  static String? _message(dynamic data) =>
      data is Map ? data['message']?.toString() : null;

  @override
  Future<Either<Failure, String?>> sendRequestReply({
    required int requestId,
    required int brokerId,
    required int? senderId,
    required List<int> unitIds,
  }) async {
    try {
      final response = await apiService!.postData(
        endPoint: EndPoints.requestReplies,
        data: {
          'brokerId': brokerId,
          'requestId': requestId,
          'unitIds': unitIds,
          'senderId': senderId,
        },
      );
      return right(_message(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, String?>> rateBroker({
    required int userId,
    required int ratedId,
    required double rate,
  }) async {
    try {
      final response = await apiService!.putData(
        endPoint: 'users/$userId/rate',
        data: {'ratedId': ratedId, 'rate': rate},
      );
      return right(_message(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, String?>> archiveRequestReply({
    required int replyId,
  }) async {
    try {
      final response = await apiService!.postData(
        endPoint: '${EndPoints.requestReplies}/archive-request-reply/$replyId',
        data: {},
      );
      return right(_message(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }

  @override
  Future<Either<Failure, int?>> makeRequestFromUnit({
    required int unitId,
    required int brokerId,
  }) async {
    try {
      final response = await apiService!.postData(
        endPoint: '${EndPoints.makeRequest}/$unitId/$brokerId',
        data: {},
      );
      final body = response.data;
      final data = body is Map ? body['data'] : null;
      final id = (data is Map ? data['id'] : null) ?? (body is Map ? body['id'] : null);
      return right(id is int ? id : int.tryParse(id?.toString() ?? ''));
    } catch (e) {
      return left(handleError(e));
    }
  }
}
