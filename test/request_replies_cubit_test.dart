import 'package:easy_deal/features/request_replies/data/request_replies_repo.dart';
import 'package:easy_deal/features/request_replies/logic/filters.dart';
import 'package:easy_deal/features/request_replies/models/current_user.dart';
import 'package:easy_deal/features/request_replies/models/reply_group.dart';
import 'package:easy_deal/features/request_replies/models/unit.dart';
import 'package:easy_deal/features/request_replies/view_model/replies_cubit.dart';
import 'package:easy_deal/lang/lang_keys.dart';
import 'package:flutter_test/flutter_test.dart';

const int kRequestId = 496;

const CurrentUser broker = CurrentUser(id: 42, name: 'وسيط', role: 'Broker');

Unit unitOf(Map<String, dynamic> json) => Unit.fromJson({'id': 1, ...json});

class FakeRepo implements RequestRepliesRepo {
  FakeRepo({this.payload});

  RepliesPayload? payload;
  Object? fetchError;
  Object? sendError;

  List<int>? sentUnitIds;
  int archiveCalls = 0;

  @override
  Future<RepliesPayload> fetchReplies({required int requestId}) async {
    final error = fetchError;
    if (error != null) throw error;
    return payload ??
        RepliesPayload(
          groups: const [],
          request: RequestInfo(id: requestId, ownerId: 7),
        );
  }

  @override
  Future<void> sendReply({
    required int requestId,
    required List<int> unitIds,
  }) async {
    final error = sendError;
    if (error != null) throw error;
    sentUnitIds = unitIds;
  }

  @override
  Future<RequestInfo> completeDeal({required int requestId}) async {
    return RequestInfo(id: requestId, ownerId: 7, dealDone: true);
  }

  @override
  Future<void> archiveReply({
    required int requestId,
    required int unitId,
  }) async {
    archiveCalls++;
  }
}

RepliesPayload payloadOf(
  List<Unit> units, {
  int? ownerId = 7,
  bool dealDone = false,
}) => RepliesPayload(
  groups: [ReplyGroup(brokerName: 'وسيط', userId: 9, units: units)],
  request: RequestInfo(id: kRequestId, ownerId: ownerId, dealDone: dealDone),
);

RepliesCubit cubitOf(FakeRepo repo, {CurrentUser user = broker}) =>
    RepliesCubit(repo: repo, requestId: kRequestId, currentUser: user);

void main() {
  test('الفلتر الافتراضي بيتحسب من البيانات، مش مثبّت على own', () async {
    final repo = FakeRepo(
      payload: payloadOf([
        unitOf({'modelCode': 'MC-1'}),
      ]),
    );
    final cubit = cubitOf(repo);

    await cubit.load();

    expect(cubit.state.source, UnitSource.developers);
    expect(cubit.state.visibleUnits, isNotEmpty);
    expect(cubit.state.isEmptyOverall, isFalse);
  });

  test('الخطأ حالة مستقلة: البيانات مش بتتفضّى ومفيش "لا توجد ردود"', () async {
    final repo = FakeRepo(payload: payloadOf([unitOf({})]));
    final cubit = cubitOf(repo);
    await cubit.load();

    repo.fetchError = Exception('500');
    await cubit.load();

    expect(cubit.state.failure, isNotNull);
    expect(cubit.state.failure!.messageKey, LangKeys.repliesLoadFailed);
    expect(cubit.state.groups, isNotEmpty);
    expect(cubit.state.isEmptyOverall, isFalse);
    expect(cubit.state.isLoading, isFalse);
  });

  test('أي تغيير في الفلتر بيفرّغ التحديد', () async {
    final repo = FakeRepo(
      payload: payloadOf([
        unitOf({'id': 1, 'compoundType': 'village'}),
        unitOf({'id': 2, 'compoundType': 'inside_compound'}),
      ]),
    );
    final cubit = cubitOf(repo);
    await cubit.load();

    cubit.toggleUnit(1);
    expect(cubit.state.selectedUnitIds, {1});

    cubit.changeCompound(CompoundScope.village);
    expect(cubit.state.selectedUnitIds, isEmpty);

    cubit.toggleUnit(1);
    cubit.changeSource(UnitSource.developers);
    expect(cubit.state.selectedUnitIds, isEmpty);
  });

  test('تحديد الكل بيشتغل على المرئي بس', () async {
    final repo = FakeRepo(
      payload: payloadOf([
        unitOf({'id': 1}),
        unitOf({'id': 2}),
        unitOf({'id': 3, 'modelCode': 'MC-1'}),
      ]),
    );
    final cubit = cubitOf(repo);
    await cubit.load();

    cubit.toggleSelectAll();

    // وحدة المطوّر مش مرئية في مصدر "وحداتي"
    expect(cubit.state.selectedUnitIds, {1, 2});
    expect(cubit.areAllVisibleSelected, isTrue);

    cubit.toggleSelectAll();
    expect(cubit.state.selectedUnitIds, isEmpty);
  });

  test('زرار الرد مخفي قبل وصول بيانات الطلب، ومخفي لصاحب الطلب', () async {
    final repo = FakeRepo(payload: payloadOf([unitOf({})], ownerId: 42));
    final cubit = cubitOf(repo);

    // قبل التحميل: البيانات مش موجودة، فالزرار مخفي.
    expect(cubit.canReply, isFalse);

    await cubit.load();
    expect(cubit.canReply, isFalse);

    final other = FakeRepo(payload: payloadOf([unitOf({})], ownerId: 7));
    final otherCubit = cubitOf(other);
    await otherCubit.load();
    expect(otherCubit.canReply, isTrue);
  });

  test('بعد نجاح الإرسال الزرار يتعطّل فعليًا والتحديد يتفضّى', () async {
    final repo = FakeRepo(payload: payloadOf([unitOf({})]));
    final cubit = cubitOf(repo);
    await cubit.load();
    cubit.toggleUnit(1);

    expect(await cubit.sendReply(), isTrue);

    expect(repo.sentUnitIds, [1]);
    expect(cubit.state.replySent, isTrue);
    expect(cubit.state.selectedUnitIds, isEmpty);
    // من غير تحديد مفيش إرسال تاني
    expect(await cubit.sendReply(), isFalse);
  });

  test('خطأ تجاوز حد الباكدج له رسالة خاصة بتاريخ التجديد', () async {
    final repo = FakeRepo(payload: payloadOf([unitOf({})]));
    repo.sendError = const PackageLimitException(renewalDate: '2027-01-01');
    final cubit = cubitOf(repo);
    await cubit.load();
    cubit.toggleUnit(1);

    expect(await cubit.sendReply(), isFalse);

    final failure = cubit.state.failure!;
    expect(failure.messageKey, LangKeys.packageLimitExceeded);
    expect(failure.args['date'], '2027-01-01');
  });

  test('حالة الاتفاق بتتقرا من السيرفر ومش بترجع بعد الـrefresh', () async {
    final repo = FakeRepo(payload: payloadOf([unitOf({})]));
    final client = cubitOf(
      repo,
      user: const CurrentUser(id: 42, name: 'عميل', role: 'CLIENT'),
    );
    await client.load();

    expect(client.canCompleteDeal, isTrue);

    expect(await client.completeDeal(), isTrue);
    expect(client.state.dealDone, isTrue);
    expect(client.canCompleteDeal, isFalse);

    // refresh: السيرفر هو مصدر الحقيقة
    repo.payload = payloadOf([unitOf({})], dealDone: true);
    await client.load();
    expect(client.state.dealDone, isTrue);
    expect(client.canCompleteDeal, isFalse);
  });

  test('الأرشفة بتشيل الوحدة من البيانات ومن التحديد', () async {
    final repo = FakeRepo(
      payload: payloadOf([
        unitOf({'id': 1}),
        unitOf({'id': 2}),
      ]),
    );
    final cubit = cubitOf(repo);
    await cubit.load();
    cubit.toggleUnit(1);

    expect(await cubit.archiveReply(unitOf({'id': 1})), isTrue);

    expect(repo.archiveCalls, 1);
    expect(cubit.state.totalUnits, 1);
    expect(cubit.state.selectedUnitIds, isEmpty);
  });

  test('الترتيب بيبدأ asc وبعدها بيتبادل', () async {
    final repo = FakeRepo(payload: payloadOf([unitOf({})]));
    final cubit = cubitOf(repo);
    await cubit.load();

    cubit.sortBy('unitArea');
    expect(cubit.state.sortAscending, isTrue);

    cubit.sortBy('unitArea');
    expect(cubit.state.sortAscending, isFalse);

    cubit.sortBy('status');
    expect(cubit.state.sortField, 'status');
    expect(cubit.state.sortAscending, isTrue);
  });

  test('الفراغ للفلتر حالة منفصلة عن الفراغ الكلي', () async {
    final repo = FakeRepo(
      payload: payloadOf([
        unitOf({'compoundType': 'village'}),
      ]),
    );
    final cubit = cubitOf(repo);
    await cubit.load();

    cubit.changeCompound(CompoundScope.insideCompound);

    expect(cubit.state.totalUnits, 1);
    expect(cubit.state.visibleUnits, isEmpty);
    expect(cubit.state.isEmptyForFilter, isTrue);
    expect(cubit.state.isEmptyOverall, isFalse);
  });
}
