import 'package:easy_deal/features/create_request/data/stepper_config/input_config_model.dart';
import 'package:easy_deal/features/create_request/data/stepper_config/rental_outside_config_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// المواصفة الحرفية لحالة: إيجارات خارج الكمبوند / استئجار / عمارة سكنية.
/// الترتيب هنا هو ترتيب الظهور الفعلي في النموذج.
void main() {
  const configKey = 'rentals_outside_compound_rent_in_residential_buildings';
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
      'unitDesign',
      'unitView',
      'finishingStatus',
      'furnishingStatus',
      'otherAccessories',
      'notes',
    ]);
    expectRequired(
      ['unitDesign', 'furnishingStatus'],
      [
        'groundAreaMin',
        'groundAreaMax',
        'buildingAreaMin',
        'buildingAreaMax',
        'numberOfFloors',
        'unitView',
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

  test('الحالات التانية ما اتأثرتش: العمارة التجارية الإدارية لسه زي ما هي', () {
    final commercial = configs
        .firstWhere((c) => c.key == 'rentals_outside_compound_rent_in_commercial_administrative_buildings')
        .inputs;
    final step2 = commercial.where((i) => i.step == 2).map((i) => i.name).toList();
    expect(step2, contains('detailedAddress'));
    expect(step2, contains('locationSuggestions'));
    expect(commercial.map((i) => i.name), contains('unitPriceSuggestions'));
  });
}
