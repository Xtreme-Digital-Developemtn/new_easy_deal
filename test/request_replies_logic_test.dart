import 'package:easy_deal/features/request_replies/logic/column_defs.dart';
import 'package:easy_deal/features/request_replies/logic/filters.dart';
import 'package:easy_deal/features/request_replies/logic/reply_row.dart';
import 'package:easy_deal/features/request_replies/logic/unit_display.dart';
import 'package:easy_deal/features/request_replies/logic/unit_role.dart';
import 'package:easy_deal/features/request_replies/models/additional_details.dart';
import 'package:easy_deal/features/request_replies/models/broker.dart';
import 'package:easy_deal/features/request_replies/models/current_user.dart';
import 'package:easy_deal/features/request_replies/models/reply_group.dart';
import 'package:easy_deal/features/request_replies/models/unit.dart';
import 'package:flutter_test/flutter_test.dart';

const int kRequestId = 496;

const CurrentUser me = CurrentUser(
  id: 42,
  name: 'أنا',
  phone: '01000000042',
  role: 'broker',
);

Unit unitFromJson(Map<String, dynamic> json) => Unit.fromJson({
  'id': 1,
  'ownerName': 'المالك',
  'ownerPhone': '01011111111',
  'detailedAddress': 'شارع 9، المعادي',
  'buildingNumber': '12',
  'unitNumber': '3أ',
  'phaseNo': 'المرحلة الثانية',
  'projectName': 'مشروع النيل',
  'developerName': 'مطور النيل',
  ...json,
});

void main() {
  group('resolveUnitRole', () {
    test('owner لما broker.id يساوي me.id (الـid ده user id أصلاً)', () {
      final unit = unitFromJson({
        'broker': {'id': 42, 'name': 'وسيط', 'phone': '0100'},
      });

      expect(resolveUnitRole(unit, me, kRequestId), UnitRole.owner);
    });

    test('receiver لما فيه سجل بـreceiverId == me.id ونفس الـrequestId', () {
      final unit = unitFromJson({
        'broker': {'id': 7},
        'replyLog': [
          {
            'sender_id': 7,
            'receiver_id': 42,
            'request_id': kRequestId,
            'sender_name': 'الوسيط اللي بعتلي',
            'sender_phone': '01022222222',
          },
        ],
      });

      expect(resolveUnitRole(unit, me, kRequestId), UnitRole.receiver);
    });

    test('مش receiver لو سجل الاستلام على طلب تاني', () {
      final unit = unitFromJson({
        'broker': {'id': 7},
        'replyLog': [
          {'sender_id': 7, 'receiver_id': 42, 'request_id': 999},
        ],
      });

      expect(resolveUnitRole(unit, me, kRequestId), UnitRole.outsider);
    });

    test('sender لما فيه senderId == me.id ومفيش سجل استلام', () {
      final unit = unitFromJson({
        'broker': {'id': 7},
        'replyLog': [
          {'sender_id': 42, 'receiver_id': 9, 'request_id': kRequestId},
        ],
      });

      expect(resolveUnitRole(unit, me, kRequestId), UnitRole.sender);
    });

    test('outsider مع replyLog فاضية', () {
      final unit = unitFromJson({
        'broker': {'id': 7},
        'replyLog': <Map<String, dynamic>>[],
      });

      expect(resolveUnitRole(unit, me, kRequestId), UnitRole.outsider);
    });

    test('مش بيرفع استثناء لما broker == null', () {
      final unit = unitFromJson({'modelCode': 'MC-1'});

      expect(() => resolveUnitRole(unit, me, kRequestId), returnsNormally);
      expect(resolveUnitRole(unit, me, kRequestId), UnitRole.outsider);
      expect(isDeveloperUnit(unit), isTrue);
    });

    test('وحدة ليها وسيط مش وحدة مطوّر حتى لو ليها modelCode', () {
      final unit = unitFromJson({
        'modelCode': 'MC-1',
        'broker': {'id': 7},
      });

      expect(isDeveloperUnit(unit), isFalse);
    });
  });

  group('UnitDisplay — قاعدة أ: اسم ورقم الطرف المقابل', () {
    test('المالك يشوف بيانات المالك', () {
      final display = UnitDisplay.from(
        unitFromJson({
          'broker': {'id': 42},
        }),
        me,
        kRequestId,
      );

      expect(display.contactName, 'المالك');
      expect(display.contactPhone, '01011111111');
    });

    test('المستلِم يشوف بيانات اللي بعتله، لا بيانات المالك', () {
      final display = UnitDisplay.from(
        unitFromJson({
          'broker': {'id': 7, 'name': 'وسيط تاني', 'phone': '0109'},
          'replyLog': [
            {
              'sender_id': 7,
              'receiver_id': 42,
              'request_id': kRequestId,
              'sender_name': 'الوسيط اللي بعتلي',
              'sender_phone': '01022222222',
            },
          ],
        }),
        me,
        kRequestId,
      );

      expect(display.contactName, 'الوسيط اللي بعتلي');
      expect(display.contactPhone, '01022222222');
    });

    test('المُرسِل يشوف بياناته هو', () {
      final display = UnitDisplay.from(
        unitFromJson({
          'broker': {'id': 7},
          'replyLog': [
            {'sender_id': 42, 'receiver_id': 9, 'request_id': kRequestId},
          ],
        }),
        me,
        kRequestId,
      );

      expect(display.contactName, me.name);
      expect(display.contactPhone, me.phone);
    });

    test('الغريب يشوف بيانات الوسيط، و`-` لو ناقصة', () {
      final withBroker = UnitDisplay.from(
        unitFromJson({
          'broker': {'id': 7, 'name': 'وسيط', 'phone': '01033333333'},
        }),
        me,
        kRequestId,
      );
      expect(withBroker.contactName, 'وسيط');
      expect(withBroker.contactPhone, '01033333333');

      final withoutBroker = UnitDisplay.from(unitFromJson({}), me, kRequestId);
      expect(withoutBroker.contactName, kHiddenValue);
      expect(withoutBroker.contactPhone, kHiddenValue);
    });
  });

  group('UnitDisplay — قاعدة ب: العنوان التفصيلي', () {
    test('بيظهر للمالك', () {
      final display = UnitDisplay.from(
        unitFromJson({
          'broker': {'id': 42},
        }),
        me,
        kRequestId,
      );

      expect(display.detailedAddress, 'شارع 9، المعادي');
    });

    test('بيظهر لمُرسِل وحدة المطوّر', () {
      final display = UnitDisplay.from(
        unitFromJson({
          'modelCode': 'MC-1',
          'replyLog': [
            {'sender_id': 42, 'receiver_id': 9, 'request_id': kRequestId},
          ],
        }),
        me,
        kRequestId,
      );

      expect(display.detailedAddress, 'شارع 9، المعادي');
    });

    test('محجوب عن الغريب والمستلِم', () {
      final outsider = UnitDisplay.from(
        unitFromJson({
          'broker': {'id': 7},
        }),
        me,
        kRequestId,
      );
      expect(outsider.detailedAddress, kHiddenValue);

      final receiver = UnitDisplay.from(
        unitFromJson({
          'broker': {'id': 7},
          'replyLog': [
            {'sender_id': 7, 'receiver_id': 42, 'request_id': kRequestId},
          ],
        }),
        me,
        kRequestId,
      );
      expect(receiver.detailedAddress, kHiddenValue);
    });
  });

  group('UnitDisplay — قاعدة ج: محددات الوحدة', () {
    test('المالك يشوف الخمسة كاملة', () {
      final display = UnitDisplay.from(
        unitFromJson({
          'broker': {'id': 42},
        }),
        me,
        kRequestId,
      );

      expect(display.buildingNumber, '12');
      expect(display.unitNumber, '3أ');
      expect(display.projectName, 'مشروع النيل');
      expect(display.developerName, 'مطور النيل');
      expect(display.phaseNo, 'المرحلة الثانية');
    });

    test('مُرسِل وحدة المطوّر يشوف الأربعة من غير رقم المرحلة', () {
      final display = UnitDisplay.from(
        unitFromJson({
          'modelCode': 'MC-1',
          'replyLog': [
            {'sender_id': 42, 'receiver_id': 9, 'request_id': kRequestId},
          ],
        }),
        me,
        kRequestId,
      );

      expect(display.buildingNumber, '12');
      expect(display.unitNumber, '3أ');
      expect(display.projectName, 'مشروع النيل');
      expect(display.developerName, 'مطور النيل');
      // رقم المرحلة للمالك بس — الحقل موجود لكن قيمته محجوبة.
      expect(display.phaseNo, kHiddenValue);
    });

    test('phaseNo بيرجع `-` للباقي، والحقل مش بيتحذف', () {
      for (final unit in [
        unitFromJson({
          'broker': {'id': 7},
        }),
        unitFromJson({
          'broker': {'id': 7},
          'replyLog': [
            {'sender_id': 7, 'receiver_id': 42, 'request_id': kRequestId},
          ],
        }),
      ]) {
        final display = UnitDisplay.from(unit, me, kRequestId);
        expect(display.phaseNo, kHiddenValue);
        expect(display.buildingNumber, kHiddenValue);
        expect(display.unitNumber, kHiddenValue);
        expect(display.projectName, kHiddenValue);
        expect(display.developerName, kHiddenValue);
      }
    });

    test('اسم المشروع/المطوّر بياخدوا fallback من additionalDetails', () {
      final display = UnitDisplay.from(
        Unit.fromJson({
          'id': 1,
          'broker': {'id': 42},
          'additionalDetails': {
            'projectName': 'مشروع إضافي',
            'developerName': 'مطور إضافي',
          },
        }),
        me,
        kRequestId,
      );

      expect(display.projectName, 'مشروع إضافي');
      expect(display.developerName, 'مطور إضافي');
    });

    test('raw* مش بتتأثر بالملكية — للشاشة اللي بتحجب بالصلاحية', () {
      final display = UnitDisplay.from(
        unitFromJson({
          'broker': {'id': 7},
        }),
        me,
        kRequestId,
      );

      expect(display.projectName, kHiddenValue);
      expect(display.rawProjectName, 'مشروع النيل');
      expect(display.rawDeveloperName, 'مطور النيل');
    });
  });

  group('hasData', () {
    test('بترجع true للقيمة 0 و false', () {
      final units = [
        unitFromJson({'numberOfRooms': 0, 'isArchived': false}),
      ];

      expect(hasData('numberOfRooms', units), isTrue);
      expect(hasData('isArchived', units), isTrue);
    });

    test('بترجع false للنص الفاضي والمصفوفة الفاضية والحقل الناقص', () {
      final units = [
        unitFromJson({'view': '', 'otherAccessories': <String>[]}),
      ];

      expect(hasData('view', units), isFalse);
      expect(hasData('otherAccessories', units), isFalse);
      expect(hasData('somethingMissing', units), isFalse);
    });

    test('بتدوّر جوه additionalDetails كـfallback', () {
      final units = [
        Unit.fromJson({
          'id': 1,
          'additionalDetails': {'gardenArea': 0},
        }),
      ];

      expect(hasData('gardenArea', units), isTrue);
    });

    test('بتفحص الوحدات المرئية اللي اتبعتت لها، مش غيرها', () {
      final withData = unitFromJson({'view': 'sea_view'});
      final withoutData = unitFromJson({'id': 2});

      expect(hasData('view', [withData]), isTrue);
      expect(hasData('view', [withoutData]), isFalse);
    });
  });

  group('allowedFor', () {
    test('بتمنع Broker و CLIENT بأي حالة أحرف', () {
      for (final role in ['Broker', 'BROKER', 'broker', 'CLIENT', 'Client']) {
        final user = CurrentUser(id: 1, name: 'x', role: role);
        expect(
          Roles.developerOrAdmin(user.normalizedRole),
          isFalse,
          reason: role,
        );
      }
    });

    test('بتسمح للمطوّر والأدمن بأي حالة أحرف', () {
      for (final role in ['developer', 'Developer', 'ADMIN', 'admin']) {
        final user = CurrentUser(id: 1, name: 'x', role: role);
        expect(
          Roles.developerOrAdmin(user.normalizedRole),
          isTrue,
          reason: role,
        );
      }
    });

    test('عمود العمليات لكل الأدوار ما عدا العميل', () {
      expect(Roles.anyoneButClient('client'), isFalse);
      expect(Roles.anyoneButClient('broker'), isTrue);
      expect(Roles.anyoneButClient('developer'), isTrue);
    });
  });

  group('visibleColumnsOf', () {
    test('بتشيل الأعمدة الفاضية وبتسيب الثابتة', () {
      final units = [
        unitFromJson({'status': 'available'}),
      ];
      final columns = visibleColumnsOf(
        requestRepliesColumns,
        role: 'broker',
        visibleUnits: units,
      );

      final fields = columns.map((column) => column.field).toList();
      expect(fields, contains('brokerName'));
      expect(fields, contains('status'));
      // مفيش بيانات تشطيب في الوحدات المرئية
      expect(fields, isNot(contains('finishingType')));
    });

    test('شاشة ردود الطلب: مفيش أعمدة لبيانات المالك ولا محدداته', () {
      final fields = requestRepliesColumns
          .map((column) => column.field)
          .toSet();

      expect(fields, isNot(contains('ownerName')));
      expect(fields, isNot(contains('ownerPhone')));
      expect(fields, isNot(contains('buildingNumber')));
      expect(fields, isNot(contains('unitNumber')));
      expect(fields, isNot(contains('detailedAddress')));
      expect(fields, isNot(contains('brokerPhone')));
    });

    test('اسم المشروع/المطوّر للمطوّر والأدمن بس في شاشة ردود الطلب', () {
      final units = [
        unitFromJson({'projectName': 'مشروع'}),
      ];

      final asBroker = visibleColumnsOf(
        requestRepliesColumns,
        role: 'broker',
        visibleUnits: units,
      ).map((column) => column.field);
      expect(asBroker, isNot(contains('projectName')));

      final asDeveloper = visibleColumnsOf(
        requestRepliesColumns,
        role: 'developer',
        visibleUnits: units,
      ).map((column) => column.field);
      expect(asDeveloper, contains('projectName'));
    });

    test('عدد الخلايا في الصف = عدد الأعمدة بالظبط (مفيش انزياح)', () {
      final group = ReplyGroup(
        brokerName: 'وسيط',
        units: [
          unitFromJson({
            'broker': {'id': 42},
            'status': 'sold',
          }),
          // دور مختلف تمامًا على نفس الجدول
          unitFromJson({'id': 2, 'modelCode': 'MC-1', 'status': 'new'}),
        ],
      );

      final columns = visibleColumnsOf(
        pendingRepliesColumns,
        role: 'broker',
        visibleUnits: group.units,
      );
      final rows = buildRows([group], currentUser: me, requestId: kRequestId);

      for (final row in rows) {
        final cells = columns.map(row.valueOf).toList();
        expect(cells.length, columns.length);
        expect(cells.every((cell) => cell.isNotEmpty), isTrue);
      }
    });
  });

  group('filters', () {
    // وحدات "نضيفة": من غير developerName/projectName، عشان الفلترة على
    // المصدر تتقاس زي ما هي.
    ReplyGroup groupOf(List<Map<String, dynamic>> units) => ReplyGroup(
      brokerName: 'وسيط',
      units: units.map((json) => Unit.fromJson({'id': 1, ...json})).toList(),
    );
    test('sourceOf: modelCode أو developerName = وحدة مطوّر', () {
      expect(
        sourceOf(unitFromJson({'modelCode': 'MC'})),
        UnitSource.developers,
      );
      expect(
        sourceOf(unitFromJson({'developerName': 'مطور'})),
        UnitSource.developers,
      );
      expect(sourceOf(Unit.fromJson({'id': 1})), UnitSource.own);
    });

    test('المصدر الافتراضي = أول مصدر فيه بيانات فعلًا', () {
      final onlyDevelopers = [
        groupOf([
          {'modelCode': 'MC'},
        ]),
      ];
      expect(defaultSource(onlyDevelopers), UnitSource.developers);

      final mixed = [
        groupOf([
          {'modelCode': 'MC'},
          {'id': 2},
        ]),
      ];
      expect(defaultSource(mixed), UnitSource.own);
      expect(defaultSource(const []), UnitSource.own);
    });

    test('village ليها نطاق فلترة، ووحداتها مش بتختفي', () {
      final groups = [
        groupOf([
          {'id': 1, 'compoundType': 'village'},
          {'id': 2, 'compoundType': 'inside_compound'},
        ]),
      ];

      final village = applyFilters(
        groups,
        source: UnitSource.own,
        compound: CompoundScope.village,
      );

      expect(allUnits(village).length, 1);
      expect(allUnits(village).single.id, 1);
    });

    test('بتشيل المجموعات اللي فضلت فاضية بعد الفلترة', () {
      final groups = [
        groupOf([
          {'id': 1, 'modelCode': 'MC'},
        ]),
        groupOf([
          {'id': 2},
        ]),
      ];

      final own = applyFilters(
        groups,
        source: UnitSource.own,
        compound: CompoundScope.all,
      );

      expect(own.length, 1);
      expect(own.single.units.single.id, 2);
    });

    test('أعداد الفلاتر بتتحسب على الكل مش على المفلتر', () {
      final groups = [
        groupOf([
          {'id': 1, 'modelCode': 'MC'},
          {'id': 2},
          {'id': 3, 'compoundType': 'village'},
        ]),
      ];

      expect(countForSource(groups, UnitSource.developers), 1);
      expect(countForSource(groups, UnitSource.own), 2);
      expect(
        countForCompound(groups, UnitSource.own, CompoundScope.village),
        1,
      );
    });
  });

  group('sortRows و compareCellValues', () {
    test('بترتّب رقميًا وبتحط القيم المحجوبة في الآخر', () {
      expect(compareCellValues('10', '9'), greaterThan(0));
      expect(compareCellValues('-', '9'), greaterThan(0));
      expect(compareCellValues('9', '-'), lessThan(0));
      expect(compareCellValues('-', '-'), 0);
    });

    test('الترتيب بيتبادل من غير ما يغيّر عدد الصفوف', () {
      final group = ReplyGroup(
        units: [
          unitFromJson({'id': 1, 'unitArea': 120}),
          unitFromJson({'id': 2, 'unitArea': 80}),
        ],
      );
      final rows = buildRows([group], currentUser: me, requestId: kRequestId);
      final column = pendingRepliesColumns.firstWhere(
        (column) => column.field == 'unitArea',
      );

      final asc = sortRows(rows, column);
      final desc = sortRows(rows, column, ascending: false);

      expect(asc.map((row) => row.unitId), [2, 1]);
      expect(desc.map((row) => row.unitId), [1, 2]);
      expect(asc.length, rows.length);
    });
  });

  group('pageOfRows', () {
    test('بترجع الصفحة المطلوبة وبترجع فاضية بره المدى', () {
      final group = ReplyGroup(
        units: List.generate(5, (index) => unitFromJson({'id': index + 1})),
      );
      final rows = buildRows([group], currentUser: me, requestId: kRequestId);

      expect(pageOfRows(rows, 0, 2).map((row) => row.unitId), [1, 2]);
      expect(pageOfRows(rows, 2, 2).map((row) => row.unitId), [5]);
      expect(pageOfRows(rows, 9, 2), isEmpty);
    });
  });

  group('fallback — additionalDetails والإنشاء المباشر', () {
    test('قيمة وصفية في additionalDetails بس بتظهر في العمود', () {
      final unit = Unit.fromJson({
        'id': 1,
        'additionalDetails': {'view': 'sea_view'},
      });

      expect(hasData('view', [unit]), isTrue);

      final rows = buildRows(
        [
          ReplyGroup(units: [unit]),
        ],
        currentUser: me,
        requestId: kRequestId,
      );
      final column = pendingRepliesColumns.firstWhere((c) => c.field == 'view');
      expect(rows.single.valueOf(column), 'sea_view');
    });

    test('getField/hasData بيشتغلوا على Unit مُنشأة مباشرة من غير json', () {
      const unit = Unit(
        id: 1,
        numberOfRooms: 0,
        view: 'sea_view',
        additionalDetails: AdditionalDetails(gardenArea: 0),
      );

      expect(unit.getField('view'), 'sea_view');
      expect(unit.resolveField('gardenArea'), 0);
      expect(hasData('numberOfRooms', [unit]), isTrue);
      expect(hasData('gardenArea', [unit]), isTrue);
    });

    test('UnitDisplay على وحدة مُنشأة مباشرة وbroker غايب ما بيرفعش', () {
      const unit = Unit(id: 1, broker: Broker(id: 42), ownerName: 'أنا');
      final display = UnitDisplay.from(unit, me, kRequestId);

      expect(display.role, UnitRole.owner);
      expect(display.contactName, 'أنا');

      const noBroker = Unit(id: 2, modelCode: 'MC-1');
      expect(() => UnitDisplay.from(noBroker, me, kRequestId), returnsNormally);
    });
  });
}
