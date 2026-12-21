import 'package:easy_deal/features/create_request/data/stepper_config/input_config_model.dart';
import 'package:easy_deal/features/create_request/data/stepper_config/rental_outside_config_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// المواصفة الحرفية لحالة: إيجارات خارج الكمبوند / استئجار / مصنع او ارض مصنع.
/// الترتيب هنا هو ترتيب الظهور الفعلي في النموذج.
void main() {
  const configKey = 'rentals_outside_compound_rent_in_factory_lands';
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

  test('خطوة الموقع: المدينة والمنطقة والمنطقة الفرعية بس', () {
    expect(names(2), ['cityId', 'areaId', 'subAreaId']);
    expectRequired(['cityId', 'areaId'], ['subAreaId']);
  });

  test('خطوة بيانات الوحدة', () {
    expect(names(3), [
      'groundAreaMin',
      'groundAreaMax',
      'buildingAreaMin',
      'buildingAreaMax',
      'numberOfFloors',
      'fitOutCondition',
      'shopActivity',
      'finishingStatus',
      'otherAccessories',
      'notes',
    ]);
    expectRequired(
      ['groundAreaMin', 'groundAreaMax', 'fitOutCondition', 'shopActivity'],
      [
        'buildingAreaMin',
        'buildingAreaMax',
        'numberOfFloors',
        'finishingStatus',
        'otherAccessories',
        'notes',
      ],
    );
    expect(field('notes').label, 'Notes');
  });

  test('مفيش خطوة صور', () {
    expect(names(4), isEmpty);
  });

  test('خطوة المالية', () {
    expect(names(5), ['averageUnitPriceMin', 'averageUnitPriceMax', 'rentRecurrence']);
    expectRequired(['averageUnitPriceMin', 'averageUnitPriceMax', 'rentRecurrence'], []);
    expect(field('rentRecurrence').label, 'rentFrequency');
  });

  test('الحالات التانية ما اتأثرتش: المصانع والمخازن لسه زي ما هي', () {
    for (final key in [
      'rentals_outside_compound_rent_in_factories',
      'rentals_outside_compound_rent_in_warehouse_lands',
    ]) {
      final other = configs.firstWhere((c) => c.key == key).inputs;
      final otherNames = other.map((i) => i.name).toList();
      expect(otherNames, contains('detailedAddress'));
      expect(otherNames, contains('areaSuggestions'));
      expect(otherNames, contains('unitPriceSuggestions'));
    }
  });
}
