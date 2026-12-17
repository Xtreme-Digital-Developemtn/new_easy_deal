import 'package:dartz/dartz.dart';
import 'package:easy_deal/core/app_services/local_services/cache_helper.dart';
import 'package:easy_deal/core/errors/failure.dart';
import 'package:easy_deal/core/utils/app_consts/storage_keys.dart';
import 'package:easy_deal/features/request_details/data/models/make_unit_model.dart';
import 'package:easy_deal/features/request_details/data/models/recommended_model.dart';
import 'package:easy_deal/features/request_details/data/models/replies_model.dart';
import 'package:easy_deal/features/request_details/data/models/request_details_model.dart';
import 'package:easy_deal/features/request_details/data/models/request_history_model.dart';
import 'package:easy_deal/features/request_details/data/models/sent_responses_model.dart';
import 'package:easy_deal/features/request_details/data/models/update_status_model.dart';
import 'package:easy_deal/features/request_details/data/repos/request_repo.dart';
import 'package:easy_deal/features/request_details/data/config/reply_table_columns.dart';
import 'package:easy_deal/features/request_details/presentation/view_model/request_details_cubit.dart';
import 'package:easy_deal/features/request_details/presentation/view_model/request_details_states.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// بيسجّل الباراميترات اللي اتبعتت عشان نتأكد إنها زي الويب
class _RecordingRepo implements RequestDetailsRepo {
  final calls = <String, Map<String, Object?>>{};

  @override
  Future<Either<Failure, RequestDetailsModel>> requestDetails({
    required int requestId,
  }) async => left(ServerFailure('unused'));

  @override
  Future<Either<Failure, UpdateStatusModel>> updateRequestStatus({
    required int requestId,
    required String status,
    required String userId,
    required String unitId,
  }) async {
    calls['updateStatus'] = {'requestId': requestId, 'status': status, 'userId': userId};
    return updateStatusResult;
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
    calls['pending'] = {'senderId': senderId, 'brokerId': brokerId};
    return left(ServerFailure('unused'));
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
  }) async {
    calls['replies'] = {'senderId': senderId, 'brokerId': brokerId};
    return left(ServerFailure('unused'));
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
  }) async {
    calls['recommended'] = {
      'brokerId': brokerId,
      'source': source,
      'compoundScope': compoundScope,
    };
    return recommendedResult;
  }

  Either<Failure, RecommendedModel> recommendedResult = left(ServerFailure('unused'));
  Either<Failure, String?> sendReplyResult = right('ok');
  Either<Failure, UpdateStatusModel> updateStatusResult = left(ServerFailure('unused'));

  @override
  Future<Either<Failure, String?>> sendRequestReply({
    required int requestId,
    required int brokerId,
    required int? senderId,
    required List<int> unitIds,
  }) async {
    calls['sendReply'] = {
      'requestId': requestId,
      'brokerId': brokerId,
      'senderId': senderId,
      'unitIds': unitIds,
    };
    return sendReplyResult;
  }

  @override
  Future<Either<Failure, String?>> rateBroker({
    required int userId,
    required int ratedId,
    required double rate,
  }) async {
    calls['rate'] = {'userId': userId, 'ratedId': ratedId, 'rate': rate};
    return right('ok');
  }

  @override
  Future<Either<Failure, String?>> archiveRequestReply({required int replyId}) async =>
      left(ServerFailure('unused'));

  @override
  Future<Either<Failure, int?>> makeRequestFromUnit({
    required int unitId,
    required int brokerId,
  }) async => left(ServerFailure('unused'));

  @override
  Future<Either<Failure, MakeUnitModel>> makeUnit({
    required int requestId,
    required int brokerId,
  }) async => left(ServerFailure('unused'));

  @override
  Future<Either<Failure, List<RequestHistoryItem>>> getRequestHistory({
    required int requestId,
  }) async => left(ServerFailure('unused'));
}

const _ownerId = 42;
const _clientSenderId = 42; // العميل نفسه بعت الطلب
const _otherBrokerSenderId = 77; // وسيط تاني أسند الطلب

RequestDetailsModel _request({
  String type = 'purchasing',
  String status = 'new',
  String ownerRole = 'Client',
  List<Map<String, Object?>> assignedBrokers = const [],
  String? receiverRole,
  int? numberOfReplies,
}) {
  return RequestDetailsModel.fromJson({
    'data': {
      'id': 500,
      'type': type,
      'status': status,
      'numberOfReplies': numberOfReplies,
      'receiverRole': receiverRole,
      'user': {'id': _ownerId, 'role': ownerRole, 'name': 'Owner', 'phone': '010'},
      'assignedBrokers': assignedBrokers,
    },
  });
}

Future<void> _login({required int userId, required String role, int? brokerId}) async {
  await CacheHelper.saveData(key: StorageKeys.userId, value: userId);
  await CacheHelper.saveData(key: 'userRole', value: role);
  await CacheHelper.saveData(key: StorageKeys.brokerId, value: brokerId);
}

RequestDetailsCubit _cubit(RequestDetailsModel model, {int? senderId, _RecordingRepo? repo}) {
  return RequestDetailsCubit(repo ?? _RecordingRepo())
    ..requestDetailsModel = model
    ..assignedBrokerSenderId = senderId;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();
  });

  group('الجدول المرجعي (طلب purchasing)', () {
    test('صاحب الطلب (عميل)', () async {
      await _login(userId: _ownerId, role: 'client');
      final c = _cubit(_request());
      expect(c.canViewSensitiveAttributes, isTrue);
      expect(c.canFinishRequest, isTrue);
      expect(c.canStartProcessing, isFalse);
      expect(c.canWhatsAppOwner, isFalse);
      expect(c.visibleTabs, [
        RequestDetailsTab.overview,
        RequestDetailsTab.replies,
      ]);
    });

    test('وسيط وصله الطلب من العميل مباشرة', () async {
      await _login(userId: 10, role: 'broker', brokerId: 3);
      final c = _cubit(
        _request(assignedBrokers: [
          {'brokerId': 3, 'senderId': _clientSenderId, 'role': 'client', 'name': 'C'},
        ]),
        senderId: _clientSenderId,
      );
      expect(c.canViewSensitiveAttributes, isTrue);
      expect(c.canFinishRequest, isFalse);
      expect(c.canStartProcessing, isTrue);
      expect(c.canWhatsAppOwner, isTrue);
      expect(c.visibleTabs, [
        RequestDetailsTab.overview,
        RequestDetailsTab.recommendations,
        RequestDetailsTab.replies,
        RequestDetailsTab.pendingReplies,
      ]);
    });

    test('وسيط وصله الطلب من وسيط تاني: البيانات الحساسة مخفية', () async {
      await _login(userId: 10, role: 'broker', brokerId: 3);
      final c = _cubit(_request(), senderId: _otherBrokerSenderId);
      expect(c.canViewSensitiveAttributes, isFalse);
      expect(c.showRecommendationsTab, isTrue);
    });

    test('بدء المعالجة يختفي لو الحالة مش new', () async {
      await _login(userId: 10, role: 'broker', brokerId: 3);
      expect(_cubit(_request(status: 'in_processing')).canStartProcessing, isFalse);
    });

    test('طلب منتهي يختفي لو الحالة finished', () async {
      await _login(userId: _ownerId, role: 'client');
      expect(_cubit(_request(status: 'finished')).canFinishRequest, isFalse);
    });
  });

  group('sell / rent_out', () {
    test('الردود والمعلقة والتوصيات بتختفي من عند الكل', () async {
      await _login(userId: 10, role: 'broker', brokerId: 3);
      for (final type in ['Sell', 'rent_out']) {
        final c = _cubit(_request(type: type));
        expect(c.isSellType, isTrue);
        expect(c.visibleTabs, [
          RequestDetailsTab.overview,
        ]);
      }
    });

    test('حفظ في العقارات المباشرة: العميل بعته للوسيط مباشرة', () async {
      await _login(userId: 10, role: 'broker', brokerId: 3);
      final direct = _cubit(_request(type: 'sell', assignedBrokers: [
        {'brokerId': 3, 'senderId': _clientSenderId, 'role': 'client'},
      ]));
      expect(direct.canMakeUnit, isTrue);

      final viaBroker = _cubit(_request(type: 'sell', assignedBrokers: [
        {'brokerId': 3, 'senderId': _otherBrokerSenderId, 'role': 'broker'},
      ]));
      expect(viaBroker.canMakeUnit, isFalse);

      final receiverBroker = _cubit(_request(type: 'sell', receiverRole: 'broker'));
      expect(receiverBroker.canMakeUnit, isFalse);

      final ownerIsBroker = _cubit(_request(type: 'sell', ownerRole: 'Broker'));
      expect(ownerIsBroker.canMakeUnit, isFalse);
    });

    test('حفظ في العقارات المباشرة مش للعميل', () async {
      await _login(userId: 11, role: 'client');
      expect(_cubit(_request(type: 'sell')).canMakeUnit, isFalse);
    });
  });

  test('إرسال طلب منتهي لوسطاء ممنوع', () async {
    await _login(userId: _ownerId, role: 'client');
    expect(_cubit(_request(status: 'finished')).tryOpenAssignToBrokers(), isFalse);
    expect(_cubit(_request()).tryOpenAssignToBrokers(), isTrue);
  });

  group('باراميترات الـ API', () {
    test('الوسيط: الردود بفلتر brokerId، والمعلقة بـ assignedBrokerSenderId', () async {
      await _login(userId: 10, role: 'broker', brokerId: 3);
      final repo = _RecordingRepo();
      final c = _cubit(_request(), senderId: _clientSenderId, repo: repo);
      c.loadVisibleTabsData(requestId: 500);
      await Future<void>.delayed(Duration.zero);
      expect(repo.calls['replies'], {'senderId': null, 'brokerId': 3});
      expect(repo.calls['pending'], {'senderId': _clientSenderId, 'brokerId': 3});
      // التوصيات من غير فلاتر: كلها في جدول واحد
      expect(repo.calls['recommended'], {'brokerId': 3, 'source': null, 'compoundScope': null});
    });

    test('المعلقة من غير assignedBrokerSenderId بتاخد user.id', () async {
      await _login(userId: 10, role: 'broker', brokerId: 3);
      final repo = _RecordingRepo();
      _cubit(_request(), repo: repo).loadVisibleTabsData(requestId: 500);
      await Future<void>.delayed(Duration.zero);
      expect(repo.calls['pending'], {'senderId': 10, 'brokerId': 3});
    });

    test('العميل: كل الردود من غير فلتر، ومفيش معلقة ولا توصيات', () async {
      await _login(userId: _ownerId, role: 'client');
      final repo = _RecordingRepo();
      _cubit(_request(), repo: repo).loadVisibleTabsData(requestId: 500);
      await Future<void>.delayed(Duration.zero);
      expect(repo.calls['replies'], {'senderId': null, 'brokerId': null});
      expect(repo.calls.containsKey('pending'), isFalse);
      expect(repo.calls.containsKey('recommended'), isFalse);
    });
  });

  group('كارت عدد الردود', () {
    test('numberOfReplies لو موجود', () async {
      await _login(userId: _ownerId, role: 'client');
      expect(_cubit(_request(numberOfReplies: 4)).repliesCountForCard, 4);
    });

    test('من غير قيمة: العميل ياخد إجمالي الردود، وغيره 0', () async {
      await _login(userId: _ownerId, role: 'client');
      final client = _cubit(_request())..repliesTotalCount = 7;
      expect(client.repliesCountForCard, 7);

      await _login(userId: 10, role: 'broker', brokerId: 3);
      final broker = _cubit(_request())..repliesTotalCount = 7;
      expect(broker.repliesCountForCard, 0);
    });
  });

  group('السجل', () {
    final history = [
      const RequestHistoryItem(status: 'Create'),
      const RequestHistoryItem(status: 'Assign'),
      const RequestHistoryItem(status: 'Reply', numberOfReplies: 2),
      const RequestHistoryItem(status: 'Reply', numberOfReplies: 3),
    ];

    test('أحداث الإسناد مخفية عن الوسيط اللي مش صاحب الطلب', () async {
      await _login(userId: 10, role: 'broker', brokerId: 3);
      final c = _cubit(_request())..requestHistory = history;
      expect(c.visibleHistory.map((e) => e.status), ['Create', 'Reply', 'Reply']);
      expect(c.historyRepliesCount, 5);
    });

    test('صاحب الطلب بيشوف أحداث الإسناد', () async {
      await _login(userId: _ownerId, role: 'broker', brokerId: 3);
      final c = _cubit(_request(ownerRole: 'Broker'))..requestHistory = history;
      expect(c.visibleHistory.length, 4);
    });
  });

  test('getSender بيرجّع senderId بتاع الإسناد', () async {
    await _login(userId: 10, role: 'broker', brokerId: 3);
    final c = _cubit(
      _request(assignedBrokers: [
        {'brokerId': 3, 'senderId': _clientSenderId, 'role': 'client', 'name': 'C', 'phone': '011'},
      ]),
      senderId: _clientSenderId,
    );
    expect(c.sender?.senderId, _clientSenderId);
    expect(c.sender?.name, 'C');
  });

  group('الرد على الطلب', () {
    Map<String, dynamic> unit(int id, {String? modelCode, String compound = 'inside_compound'}) => {
          'id': id,
          'modelCode': modelCode,
          'compoundType': compound,
          'floor': 'ground',
        };

    RequestDetailsModel assigned() => _request(assignedBrokers: [
          {'brokerId': 3, 'senderId': _clientSenderId, 'role': 'client', 'name': 'C'},
        ]);

    /// رد لكل وحدة
    List<ReplyData> replies(List<int> unitIds) => RepliesModel.fromJson({
          'data': [
            for (final id in unitIds)
              {'id': 100 + id, 'brokerName': 'B', 'units': [unit(id)]},
          ],
        }).data!;

    test('وحدة اختفت من الردود بعد الريفرش مابتتبعتش في الرد', () async {
      await _login(userId: 10, role: 'broker', brokerId: 3);
      final repo = _RecordingRepo();
      final c = _cubit(assigned(), repo: repo)
        ..repliesList = replies([1, 2])
        ..toggleAllUnits(ReplyTableKind.replies, true)
        ..repliesList = replies([2, 3]);

      // العدد متساوي (2 و 2) بس الوحدة 3 مش مختارة
      expect(c.isAllSelected(ReplyTableKind.replies), isFalse);
      await c.sendReply(ReplyTableKind.replies);
      expect(repo.calls['sendReply']?['unitIds'], [2]);
    });

    test('لو كل المختار اختفى من التوصيات مفيش طلب', () async {
      await _login(userId: 10, role: 'broker', brokerId: 3);
      final repo = _RecordingRepo();
      List<RecommendedData> units(int id) =>
          RecommendedModel.fromJson({'data': [unit(id)]}).data!;
      final c = _cubit(assigned(), repo: repo)
        ..recommendedList = units(1)
        ..toggleUnitSelection(ReplyTableKind.recommendations, 1, true)
        ..recommendedList = units(2);

      await c.sendReply(ReplyTableKind.recommendations);
      expect(repo.calls.containsKey('sendReply'), isFalse);
      expect(c.isRepliedFromRecommendations, isFalse);
    });

    test('رد التوصيات بيبعت الوحدات المختارة والـ senderId بتاع الإسناد', () async {
      await _login(userId: 10, role: 'broker', brokerId: 3);
      final repo = _RecordingRepo();
      final c = _cubit(assigned(), senderId: _clientSenderId, repo: repo)
        ..recommendedList = RecommendedModel.fromJson({
          'data': [unit(1), unit(2)],
        }).data!;

      c.toggleAllUnits(ReplyTableKind.recommendations, true);
      expect(c.selectedRecommendedUnitIds, {1, 2});
      expect(c.isAllSelected(ReplyTableKind.recommendations), isTrue);

      await c.sendReply(ReplyTableKind.recommendations);
      expect(repo.calls['sendReply'], {
        'requestId': 500,
        'brokerId': 3,
        'senderId': _clientSenderId,
        'unitIds': [1, 2],
      });
      expect(c.isRepliedFromRecommendations, isTrue);
      expect(c.isRepliedFromReplies, isFalse);

      // بعد النجاح الزرار مقفول: مفيش طلب تاني
      repo.calls.remove('sendReply');
      await c.sendReply(ReplyTableKind.recommendations);
      expect(repo.calls.containsKey('sendReply'), isFalse);
    });

    test('من غير اختيار مفيش طلب', () async {
      await _login(userId: 10, role: 'broker', brokerId: 3);
      final repo = _RecordingRepo();
      final c = _cubit(assigned(), repo: repo);
      await c.sendReply(ReplyTableKind.replies);
      expect(repo.calls.containsKey('sendReply'), isFalse);
      expect(c.isRepliedFromReplies, isFalse);
    });

    test('فشل الرد بسبب الباقة: الزرار يفضل متاح', () async {
      await _login(userId: 10, role: 'broker', brokerId: 3);
      final repo = _RecordingRepo()..sendReplyResult = left(ServerFailure('operations_limit_exceeded'));
      final c = _cubit(assigned(), repo: repo)
        ..repliesList = replies([7])
        ..toggleUnitSelection(ReplyTableKind.replies, 7, true);
      await c.sendReply(ReplyTableKind.replies);
      expect(repo.calls['sendReply']?['unitIds'], [7]);
      expect(c.isRepliedFromReplies, isFalse);
    });

    test('الردود بتعرض كل الوحدات من غير فلتر', () async {
      await _login(userId: 10, role: 'broker', brokerId: 3);
      final c = _cubit(assigned())
        ..repliesList = RepliesModel.fromJson({
          'data': [
            {
              'id': 1,
              'brokerName': 'B',
              'units': [unit(1), unit(2, modelCode: 'M'), unit(3, compound: 'outside_compound')],
            },
          ],
        }).data!;
      expect(c.replyRows.map((r) => r.unitId), [1, 2, 3]);
      expect(c.replyColumns, contains('floor'));
    });

    test('العميل بيشوف "تم التعامل" ومش بيشوف الخيارات', () async {
      await _login(userId: _ownerId, role: 'client');
      final c = _cubit(_request());
      expect(c.showDealColumn, isTrue);
      expect(c.showOperationsColumn, isFalse);
      expect(c.showReplyButtonInReplies, isFalse);
    });

    test('"تم التعامل" بينهي الطلب ويفتح تقييم الوسيط', () async {
      await _login(userId: _ownerId, role: 'client');
      final repo = _RecordingRepo()
        ..updateStatusResult = right(UpdateStatusModel.fromJson({
          'message': 'ok',
          'data': {'status': 'finished'},
        }));
      final c = _cubit(_request(), repo: repo);
      final states = <Object>[];
      final sub = c.stream.listen(states.add);
      await c.finishDeal(replyBrokerId: 9);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(repo.calls['updateStatus']?['status'], 'finished');
      expect(c.dealClicked, isTrue);
      expect(c.showDealColumn, isFalse);
      expect(c.isFinished, isTrue);
      expect(states.whereType<ShowRateBrokerState>().single.brokerId, 9);
    });

    test('التقييم = متوسط البنود مقرّب لرقمين', () async {
      expect(RequestDetailsCubit.averageRating([5, 4, 4, 4]), 4.25);
      expect(RequestDetailsCubit.averageRating([5, 4, 4, 3]), 4.0);
      expect(RequestDetailsCubit.averageRating([1, 2, 2, 2]), 1.75);
      expect(RequestDetailsCubit.averageRating([5, 5, 4]), 4.67);

      await _login(userId: _ownerId, role: 'client');
      final repo = _RecordingRepo();
      await _cubit(_request(), repo: repo).rateBroker(brokerId: 9, ratings: [5, 4, 4, 4]);
      expect(repo.calls['rate'], {'userId': _ownerId, 'ratedId': 9, 'rate': 4.25});
    });
  });
}
