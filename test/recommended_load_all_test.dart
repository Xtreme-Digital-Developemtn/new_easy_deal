import 'package:dartz/dartz.dart';
import 'package:easy_deal/core/app_services/local_services/cache_helper.dart';
import 'package:easy_deal/core/errors/failure.dart';
import 'package:easy_deal/core/utils/app_consts/storage_keys.dart';
import 'package:easy_deal/features/request_details/data/models/recommended_model.dart';
import 'package:easy_deal/features/request_details/data/repos/request_repo.dart';
import 'package:easy_deal/features/request_details/presentation/view_model/request_details_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// سيرفر وهمي فيه [total] وحدة توصية بيرجّعهم صفحات بـ limit و offset زي
/// `requests/recommend/units`، ومعاه تأخير بسيط زي الشبكة.
class _PagedRepo extends Fake implements RequestDetailsRepo {
  _PagedRepo(this.total);

  final int total;
  int calls = 0;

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
  }) async {
    calls++;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final end = (offset + limit).clamp(0, total);
    return right(RecommendedModel.fromJson({
      'data': [
        for (var i = offset; i < end; i++) {'id': i + 1, 'unitArea': 100 + i},
      ],
      'count': total,
    }));
  }
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 300));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();
    await CacheHelper.saveData(key: StorageKeys.brokerId, value: 3);
  });

  test('التوصيات بتتجاب كلها (24 وحدة = 3 صفحات في الويب)', () async {
    final c = RequestDetailsCubit(_PagedRepo(24));
    await c.getRecommendedUnits(requestId: 97);
    await _settle();
    expect(c.recommendedRows.length, 24);
    expect(c.recommendedRows.map((r) => r.unitId).toSet().length, 24);
    expect(c.recommendedHasMore, isFalse);
    expect(c.isLoadingMoreRecommended, isFalse);
  });

  test('نداءين في نفس الوقت (فتح الصفحة + فتح التاب) برضه بيجيبوا الـ24 من غير تكرار',
      () async {
    final c = RequestDetailsCubit(_PagedRepo(24));
    // loadVisibleTabsData و initState بتاع التاب بينادوا الاتنين ورا بعض
    c.getRecommendedUnits(requestId: 97);
    c.getRecommendedUnits(requestId: 97);
    await _settle();
    expect(c.recommendedRows.length, 24);
    expect(c.recommendedRows.map((r) => r.unitId).toSet().length, 24);
    expect(c.recommendedHasMore, isFalse);
  });
}
