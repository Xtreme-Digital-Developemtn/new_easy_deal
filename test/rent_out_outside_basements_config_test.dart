import 'package:easy_deal/features/create_request/data/stepper_config/input_config_model.dart';
import 'package:easy_deal/features/create_request/data/stepper_config/rental_outside_config_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// المواصفة الحرفية لحالة: إيجارات خارج الكمبوند / تأجير / بيزمنت.
/// الترتيب هنا هو ترتيب الظهور الفعلي في النموذج.
void main() {
  const configKey = 'rentals_outside_compound_rent_out_basements';
  final configs = RentalOutsideCompoundConfigService().getInputConfigs();
  final allInputs = configs.firstWhere((c) => c.key == configKey).inputs;

  List<String> names(int step) =>
      allInputs.where((i) => i.step == step).map((i) => i.name).toList();

  InputConfig field(String name) => allInputs.firstWhere((i) => i.name == name);

  void expectRequired(List<String> required, List<String> optional) {
    for (final name in required) {
      expect(field(name).required, isTrue, reason: '$name اجباري');
    }
    for (final name in optional) {
      expect(field(name).required, isFalse, reason: '$name مش اجباري');
    }
  }

  test('خطوة الموقع', () {
    expect(names(2), ['cityId', 'areaId', 'subAreaId', 'detailedAddress', 'addressLink']);
    expectRequired(['cityId', 'areaId', 'detailedAddress'], ['subAreaId', 'addressLink']);
    expect(field('addressLink').type, InputFieldType.url);
  });

  test('خطوة بيانات الوحدة', () {
    expect(names(3), [
      'unitNumber',
      'buildingNumber',
      'unitArea',
      'rooms',
      'bathRooms',
      'unitLayoutStatus',
      'finishingStatus',
      'furnishingStatus',
      'otherAccessories',
      'notes',
    ]);
    expectRequired(
      [
        'unitNumber',
        'buildingNumber',
        'unitArea',
        'rooms',
        'bathRooms',
        'unitLayoutStatus',
        'finishingStatus',
        'furnishingStatus',
      ],
      ['otherAccessories', 'notes'],
    );
    expect(field('notes').label, 'Notes', reason: 'ملاحظات مش وصف العقار');
  });

  test('خطوة الصور: الرئيسية وصور المعرض بس', () {
    expect(names(4), ['mainImage', 'galleryImages']);
    expect(field('galleryImages').label, 'galleryImagesWithFinancialStatement');
    expectRequired([], ['mainImage', 'galleryImages']);
  });

  test('خطوة المالية', () {
    expect(names(5), [
      'unitPrice',
      'unitPriceDaily',
      'rentRecurrence',
      'requiredInsurance',
      'requiredInsuranceValue',
      'otherExpenses',
    ]);
    expectRequired(
      ['unitPrice', 'rentRecurrence'],
      ['unitPriceDaily', 'requiredInsurance', 'requiredInsuranceValue', 'otherExpenses'],
    );
    expect(field('rentRecurrence').label, 'rentFrequency', reason: 'تكرار الإيجار مش دورية الإيجار');
  });

  test('الحالات التانية ما اتأثرتش: الدوبلكس لسه زي ما هو', () {
    final duplexes = configs
        .firstWhere((c) => c.key == 'rentals_outside_compound_rent_out_duplexes')
        .inputs;
    expect(duplexes.firstWhere((i) => i.name == 'addressLink').required, isTrue);
    expect(duplexes.any((i) => i.name == 'video'), isTrue);
  });
}
