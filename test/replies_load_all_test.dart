import 'package:dartz/dartz.dart';
import 'package:easy_deal/core/app_services/local_services/cache_helper.dart';
import 'package:easy_deal/core/errors/failure.dart';
import 'package:easy_deal/core/utils/app_consts/session_cache.dart';
import 'package:easy_deal/core/utils/app_consts/storage_keys.dart';
import 'package:easy_deal/features/request_details/data/models/replies_model.dart';
import 'package:easy_deal/features/request_details/data/models/sent_responses_model.dart';
import 'package:easy_deal/features/request_details/data/repos/request_repo.dart';
import 'package:easy_deal/features/request_details/presentation/view_model/request_details_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// سيرفر وهمي فيه [total] رد و[total] رد معلق بيرجّعهم صفحات بـ limit و
/// offset، ومعاه تأخير بسيط زي الشبكة.
class _PagedRepo extends Fake implements RequestDetailsRepo {
  _PagedRepo(this.total);

  final int total;

  Future<void> _delay() =>
      Future<void>.delayed(const Duration(milliseconds: 5));

  @override
  Future<Either<Failure, RepliesModel>> getReplies({
    required int requestId,
    int? brokerId,
    int? senderId,
    int limit = 10,
    int offset = 0,
    String sort = 'desc',
    String sortBy = 'id',
  }) async {
    await _delay();
    final end = (offset + limit).clamp(0, total);
    return right(RepliesModel.fromJson({
      'data': [
        for (var i = offset; i < end; i++)
          {
            'id': i + 1,
            'brokerName': 'B$i',
            'units': [
              {'id': 1000 + i, 'unitArea': 100 + i},
            ],
          },
      ],
      'count': total,
    }));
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
  }) async {
    await _delay();
    final end = (offset + limit).clamp(0, total);
    return right(SentResponsesModel.fromJson({
      'data': [
        for (var i = offset; i < end; i++) {'id': i + 1, 'unitArea': 100 + i},
      ],
      'count': total,
    }));
  }
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 300));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();
    await CacheHelper.saveData(key: StorageKeys.brokerId, value: 3);
    await CacheHelper.saveData(key: StorageKeys.userId, value: 10);
    await CacheHelper.saveData(key: SessionCache.userRoleKey, value: 'broker');
  });

  test('الردود بتتجاب كلها من غير "تحميل المزيد"', () async {
    final c = RequestDetailsCubit(_PagedRepo(24));
    // نداءين ورا بعض (فتح الصفحة + فتح التاب) من غير تكرار
    c.getReplies(requestId: 97);
    c.getReplies(requestId: 97);
    await _settle();
    expect(c.replyRows.length, 24);
    expect(c.replyRows.map((r) => r.unitId).toSet().length, 24);
    expect(c.repliesHasMore, isFalse);
    expect(c.isLoadingMoreReplies, isFalse);
  });

  test('الردود المعلقة بتتجاب كلها من غير "تحميل المزيد"', () async {
    final c = RequestDetailsCubit(_PagedRepo(24));
    c.getSentResponses(requestId: 97);
    c.getSentResponses(requestId: 97);
    await _settle();
    expect(c.pendingRows.length, 24);
    expect(c.pendingRows.map((r) => r.unitId).toSet().length, 24);
    expect(c.sentResponsesHasMore, isFalse);
    expect(c.isLoadingMoreSentResponses, isFalse);
  });
}
