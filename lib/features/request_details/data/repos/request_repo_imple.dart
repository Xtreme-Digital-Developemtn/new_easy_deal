import 'package:easy_deal/core/extensions/log_util.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../main_imports.dart';
import '../models/make_unit_model.dart';
import '../models/recommended_model.dart';
import '../models/replies_model.dart';
import '../models/request_details_model.dart';
import '../models/request_history_model.dart';
import '../models/sent_responses_model.dart';
import '../models/update_status_model.dart';
import 'request_repo.dart';

class RequestDetailsRepoImpl implements RequestDetailsRepo {
  RequestDetailsRepoImpl(this.apiService);

  final ApiService apiService;

  /// أي خطأ (شبكة أو parsing) بيتحوّل لـ[Failure] بدل ما يطلع لفوق
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() request) async {
    try {
      return right(await request());
    } catch (e) {
      return left(handleError(e));
    }
  }

  static Map<String, dynamic> _pageQuery(
    int limit,
    int offset,
    String sort,
    String sortBy,
  ) => {'limit': limit, 'offset': offset, 'sort': sort, 'sortBy': sortBy};

  static bool _hasId(int? id) => id != null && id != 0;

  /// رسالة السيرفر لو موجودة
  static String? _message(dynamic data) =>
      data is Map ? data['message']?.toString() : null;

  @override
  Future<Either<Failure, RequestDetailsModel>> requestDetails({
    required int requestId,
  }) async {
    try {
      final response = await apiService.getData(
        endPoint: '${EndPoints.requests}/$requestId',
      );
      return _parseRequestDetails(response.data);
    } catch (e) {
      return left(handleError(e));
    }
  }

  /// لو الريسبونس وصل 200 والغلط هنا، يبقى مشكلة parsing مش شبكة
  static Either<Failure, RequestDetailsModel> _parseRequestDetails(
    dynamic json,
  ) {
    try {
      return right(RequestDetailsModel.fromJson(json));
    } catch (e, stack) {
      logSuccess('🧩 [PARSE ERROR] requestDetails: $e');
      logSuccess("$stack");
      return left(ServerFailure(LangKeys.cannotReadRequestData.tr()));
    }
  }

  @override
  Future<Either<Failure, UpdateStatusModel>> updateRequestStatus({
    required int requestId,
    required String status,
    required String userId,
    required String unitId,
  }) => _guard(() async {
    final response = await apiService.postData(
      endPoint: '${EndPoints.updateRequestStatus}/$requestId',
      data: {'status': status, 'unitId': unitId, 'userId': userId},
    );
    return UpdateStatusModel.fromJson(response.data);
  });

  @override
  Future<Either<Failure, SentResponsesModel>> getSentResponses({
    required int requestId,
    int? senderId,
    int? brokerId,
    int limit = 10,
    int offset = 0,
    String sort = 'desc',
    String sortBy = 'id',
  }) => _guard(() async {
    final response = await apiService.getData(
      endPoint: EndPoints.sentResponses,
      query: {
        ..._pageQuery(limit, offset, sort, sortBy),
        'requestId': requestId,
        if (_hasId(senderId)) 'senderId': senderId,
        if (_hasId(brokerId)) 'brokerId': brokerId,
      },
    );
    return SentResponsesModel.fromJson(response.data);
  });

  @override
  Future<Either<Failure, RepliesModel>> getReplies({
    required int requestId,
    int? brokerId,
    int? senderId,
    int limit = 10,
    int offset = 0,
    String sort = 'desc',
    String sortBy = 'id',
  }) => _guard(() async {
    final response = await apiService.getData(
      endPoint: EndPoints.requestReplies,
      query: {
        ..._pageQuery(limit, offset, sort, sortBy),
        'requestId': requestId,
        if (_hasId(brokerId)) 'brokerId': brokerId,
        if (_hasId(senderId)) 'senderId': senderId,
      },
    );
    return RepliesModel.fromJson(response.data);
  });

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
  }) => _guard(() async {
    final response = await apiService.getData(
      endPoint: '${EndPoints.recommendUnits}/$requestId/$brokerId',
      query: {
        ..._pageQuery(limit, offset, sort, sortBy),
        // فلترة التوصيات بتتم في السيرفر (request.service.ts في الويب)
        if (source != null) 'source': source,
        if (compoundScope != null) 'compoundScope': compoundScope,
      },
    );
    return RecommendedModel.fromJson(response.data);
  });

  @override
  Future<Either<Failure, MakeUnitModel>> makeUnit({
    required int requestId,
    required int brokerId,
  }) => _guard(() async {
    final response = await apiService.postData(
      endPoint: '${EndPoints.makeUnit}/$requestId/$brokerId',
    );
    return MakeUnitModel.fromJson(response.data);
  });

  @override
  Future<Either<Failure, List<RequestHistoryItem>>> getRequestHistory({
    required int requestId,
  }) => _guard(() async {
    final response = await apiService.getData(
      endPoint: '${EndPoints.requests}/history/$requestId',
    );
    return RequestHistoryItem.listFromResponse(response.data);
  });

  @override
  Future<Either<Failure, String?>> sendRequestReply({
    required int requestId,
    required int brokerId,
    required int? senderId,
    required List<int> unitIds,
  }) => _guard(() async {
    final response = await apiService.postData(
      endPoint: EndPoints.requestReplies,
      data: {
        'brokerId': brokerId,
        'requestId': requestId,
        'unitIds': unitIds,
        'senderId': senderId,
      },
    );
    return _message(response.data);
  });

  @override
  Future<Either<Failure, String?>> rateBroker({
    required int userId,
    required int ratedId,
    required double rate,
  }) => _guard(() async {
    final response = await apiService.putData(
      endPoint: 'users/$userId/rate',
      data: {'ratedId': ratedId, 'rate': rate},
    );
    return _message(response.data);
  });

  @override
  Future<Either<Failure, String?>> archiveRequestReply({
    required int replyId,
  }) => _guard(() async {
    final response = await apiService.postData(
      endPoint: '${EndPoints.requestReplies}/archive-request-reply/$replyId',
      data: {},
    );
    return _message(response.data);
  });

  @override
  Future<Either<Failure, int?>> makeRequestFromUnit({
    required int unitId,
    required int brokerId,
  }) => _guard(() async {
    final response = await apiService.postData(
      endPoint: '${EndPoints.makeRequest}/$unitId/$brokerId',
      data: {},
    );
    final body = response.data;
    if (body is! Map) return null;
    final data = body['data'];
    final id = (data is Map ? data['id'] : null) ?? body['id'];
    return id is int ? id : int.tryParse(id?.toString() ?? '');
  });
}
