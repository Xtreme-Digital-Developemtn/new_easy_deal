import 'package:easy_deal/features/request_details/data/config/package_limit.dart';
import 'package:easy_deal/features/request_details/data/config/reply_table_columns.dart';
import 'package:easy_deal/features/request_details/data/config/reply_units_logic.dart';
import 'package:flutter_test/flutter_test.dart';

/// قواعد جداول الردود — مطابقة لـ request-replies / request-pending-replies /
/// request-recommendations في الويب (Nourhan_phase2).
void main() {
  group('فلتر المصدر والكمبوند', () {
    test('الوحدة من المطورين لو فيها modelCode أو developerName', () {
      expect(ReplyUnitsLogic.unitSource({'modelCode': 'M1'}), UnitSourceFilter.developers);
      expect(ReplyUnitsLogic.unitSource({'model_code': 'M1'}), UnitSourceFilter.developers);
      expect(ReplyUnitsLogic.unitSource({'developerName': 'Dev'}), UnitSourceFilter.developers);
      expect(ReplyUnitsLogic.unitSource({'modelCode': ''}), UnitSourceFilter.own);
      expect(ReplyUnitsLogic.unitSource({'id': 1}), UnitSourceFilter.own);
    });

    test('الكمبوند بيتقارن lowercase مع compoundType أو compound_type', () {
      final inside = {'compoundType': 'Inside_Compound'};
      final outside = {'compound_type': 'outside_compound'};
      expect(ReplyUnitsLogic.matchesFilters(inside, UnitSourceFilter.own, CompoundFilter.insideCompound), isTrue);
      expect(ReplyUnitsLogic.matchesFilters(inside, UnitSourceFilter.own, CompoundFilter.outsideCompound), isFalse);
      expect(ReplyUnitsLogic.matchesFilters(outside, UnitSourceFilter.own, CompoundFilter.outsideCompound), isTrue);
      expect(ReplyUnitsLogic.matchesFilters(outside, UnitSourceFilter.own, CompoundFilter.all), isTrue);
      expect(ReplyUnitsLogic.matchesFilters(outside, UnitSourceFilter.developers, CompoundFilter.all), isFalse);
    });

    test('قيم الـAPI', () {
      expect(UnitSourceFilter.developers.apiValue, 'developers');
      expect(UnitSourceFilter.own.apiValue, 'own');
      expect(CompoundFilter.insideCompound.apiValue, 'inside_compound');
      expect(CompoundFilter.outsideCompound.apiValue, 'outside_compound');
      expect(CompoundFilter.all.apiValue, 'all');
    });
  });

  group('hasDataInColumn', () {
    test('العمود يظهر لو وحدة واحدة على الأقل فيها قيمة', () {
      final units = [
        {'floor': null},
        {'floor': 'ground'},
      ];
      expect(ReplyUnitsLogic.hasDataInColumn(units, 'floor'), isTrue);
      expect(ReplyUnitsLogic.hasDataInColumn(units, 'view'), isFalse);
    });

    test('"" وقائمة فاضية = مفيش بيانات', () {
      expect(ReplyUnitsLogic.hasDataInColumn([{'notes': ''}], 'notes'), isFalse);
      expect(ReplyUnitsLogic.hasDataInColumn([{'otherSubAreas': []}], 'otherSubAreas'), isFalse);
    });

    test('الصفر بيانات في الردود، وفاضي في التوصيات', () {
      final units = [{'numberOfRooms': 0}];
      expect(ReplyUnitsLogic.hasDataInColumn(units, 'numberOfRooms'), isTrue);
      expect(ReplyUnitsLogic.hasDataInColumn(units, 'numberOfRooms', zeroIsEmpty: true), isFalse);
    });

    test('fallback لـ additionalDetails ولـ project.managementTeam', () {
      expect(
        ReplyUnitsLogic.hasDataInColumn([
          {'additionalDetails': {'gardenArea': 50}},
        ], 'gardenArea'),
        isTrue,
      );
      expect(
        ReplyUnitsLogic.hasDataInColumn([
          {'project': {'managementTeam': 'Team'}},
        ], 'managementTeam'),
        isTrue,
      );
    });
  });

  group('أعمدة "الردود" حسب الدور', () {
    test('المشروع والمرحلة والمطور مخفيين عن broker و client', () {
      for (final role in ['broker', 'client']) {
        final keys = ReplyTableColumns.keysFor(ReplyTableKind.replies, userRole: role);
        expect(keys, isNot(contains('projectName')));
        expect(keys, isNot(contains('phaseNo')));
        expect(keys, isNot(contains('developerName')));
      }
      final admin = ReplyTableColumns.keysFor(ReplyTableKind.replies, userRole: 'admin');
      expect(admin, containsAll(['projectName', 'phaseNo', 'developerName']));
    });

    test('رقم العقار ورقم الوحدة مش في "الردود" (متعلّقين في الويب)', () {
      final keys = ReplyTableColumns.keysFor(ReplyTableKind.replies, userRole: 'admin');
      expect(keys, isNot(contains('buildingNumber')));
      expect(keys, isNot(contains('unitNumber')));
    });

    test('المعلقة والتوصيات من غير شرط دور', () {
      for (final kind in [ReplyTableKind.pendingReplies, ReplyTableKind.recommendations]) {
        expect(ReplyTableColumns.keysFor(kind, userRole: 'broker'), contains('projectName'));
      }
      expect(
        ReplyTableColumns.keysFor(ReplyTableKind.recommendations, userRole: 'broker').take(2),
        ['ownerName', 'ownerPhone'],
      );
    });

    test('كل عمود ليه تعريف وعنوان', () {
      for (final kind in ReplyTableKind.values) {
        for (final key in ReplyTableColumns.keysFor(kind, userRole: 'admin')) {
          expect(ReplyTableColumns.field(key), isNotNull, reason: key);
        }
      }
    });
  });

  group('الردود المعلقة: المرسل والخصوصية', () {
    const me = 10;
    const requestId = 500;

    test('isSender: بعت الوحدة ومش مستلمها على نفس الطلب', () {
      expect(
        ReplyUnitsLogic.isSender({
          'replyLog': [
            {'sender_id': me, 'receiver_id': 20, 'request_id': requestId},
          ],
        }, userId: me, requestId: requestId),
        isTrue,
      );
      expect(
        ReplyUnitsLogic.isSender({
          'replyLog': [
            {'sender_id': me, 'receiver_id': 20, 'request_id': requestId},
            {'sender_id': 30, 'receiver_id': me, 'request_id': requestId},
          ],
        }, userId: me, requestId: requestId),
        isFalse,
      );
      expect(ReplyUnitsLogic.isSender({'replyLog': []}, userId: me, requestId: requestId), isFalse);
    });

    test('وحدة الوسيط نفسه: اسم وتليفون المالك', () {
      final s = ReplyUnitsLogic.pendingSender(
        {'broker': {'id': me, 'name': 'B'}, 'ownerName': 'Owner', 'ownerPhone': '011'},
        userId: me,
        requestId: requestId,
      );
      expect(s.name, 'Owner');
      expect(s.phone, '011');
    });

    test('وحدة مطور أنا اللي بعتها: اسمي وتليفوني', () {
      final s = ReplyUnitsLogic.pendingSender(
        {
          'modelCode': 'M1',
          'replyLog': [
            {'sender_id': me, 'receiver_id': 20, 'request_id': requestId},
          ],
        },
        userId: me,
        requestId: requestId,
        currentUserName: 'Me',
        currentUserPhone: '012',
      );
      expect(s.name, 'Me');
      expect(s.phone, '012');
    });

    test('غير كده: بيانات broker الوحدة', () {
      final s = ReplyUnitsLogic.pendingSender(
        {'broker': {'id': 99, 'name': 'Other', 'phone': '015'}},
        userId: me,
        requestId: requestId,
      );
      expect(s.name, 'Other');
      expect(s.phone, '015');
    });

    test('الخانات الخاصة بتظهر بس لوحدتي أو وحدة مطور بعتها', () {
      expect(
        ReplyUnitsLogic.canSeePendingPrivateCells({'broker': {'id': me}}, userId: me, requestId: requestId),
        isTrue,
      );
      expect(
        ReplyUnitsLogic.canSeePendingPrivateCells({'broker': {'id': 99}}, userId: me, requestId: requestId),
        isFalse,
      );
    });
  });

  test('phaseNo مخفي حتى في وحدة مطور أنا بعتها', () {
    final unit = {
      'modelCode': 'M1',
      'replyLog': [
        {'sender_id': 10, 'receiver_id': 20, 'request_id': 500},
      ],
    };
    expect(ReplyUnitsLogic.canSeePendingCell(unit, 'projectName', userId: 10, requestId: 500), isTrue);
    expect(ReplyUnitsLogic.canSeePendingCell(unit, 'phaseNo', userId: 10, requestId: 500), isFalse);
    expect(ReplyUnitsLogic.canSeePendingCell(unit, 'floor', userId: 99, requestId: 500), isTrue);
  });

  test('رسالة استنفاد الباقة', () {
    expect(PackageLimit.isExhausted('operations_limit_exceeded'), isTrue);
    expect(PackageLimit.isExhausted('You exceeded maximum allowed operations'), isTrue);
    expect(PackageLimit.isExhausted('تم استنفاذ العدد المسموح'), isTrue);
    expect(PackageLimit.isExhausted('Not found'), isFalse);
    expect(PackageLimit.isExhausted(null), isFalse);
  });
}
