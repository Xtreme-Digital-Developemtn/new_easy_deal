import 'package:dartz/dartz.dart';

import '../../../../core/utils/app_consts/session_cache.dart';
import '../../../../core/utils/enums.dart';
import '../../../../main_imports.dart';
import '../../../profile/presentation/view_model/profile_cubit.dart';
import '../models/all_request_model.dart';
import 'requests_repo.dart';

class RequestsRepoImpl implements RequestsRepo {
  final ApiService? apiService;

  RequestsRepoImpl(this.apiService);

  @override
  Future<Either<Failure, AllRequestModel>> getAllRequests({
    required int limit,
    required int offset,
    required RequestType type,
    required BuildContext context,
    Map<String, dynamic>? filters,
  }) async {
    try {
      final response = await apiService!.getData(
        endPoint: EndPoints.requests,
        query: {
          'limit': limit,
          'offset': offset,
          'sort': 'desc',
          'sortBy': 'id',
          ..._ownerFilter(context, type),
          ...?filters,
        },
      );

      return right(AllRequestModel.fromJson(response.data));
    } catch (e) {
      return left(handleError(e));
    }
  }

  /// فلتر صاحب القايمة: الوسيط فلتره بيختلف حسب التاب، والعميل بيشوف
  /// طلباته هو بس.
  Map<String, dynamic> _ownerFilter(BuildContext context, RequestType type) {
    final profile = context.read<ProfileCubit>().clientProfileModel!.data!;
    if (CacheHelper.getData(key: SessionCache.userRoleKey) != 'broker') {
      return {'userId': profile.id};
    }
    switch (type) {
      case RequestType.sent:
        return {'userId': profile.id};
      case RequestType.received:
        return {'brokerId': profile.brokerId};
      case RequestType.assigned:
        return {'senderId': profile.id};
    }
  }
}
