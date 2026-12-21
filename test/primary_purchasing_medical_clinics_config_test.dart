import 'package:easy_deal/features/create_request/data/stepper_config/input_config_model.dart';
import 'package:easy_deal/features/create_request/data/stepper_config/purchasing_config_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// المواصفة الحرفية لحالة: برايمري داخل الكمبوند / شراء / عيادة طبية.
void main() {
  const configKey = 'primary_inside_compound_purchasing_medical_clinics';
  final configs = PurchasingConfigService().getInputConfigs();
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
    expect(names(2).toSet(), {'cityId', 'areaId', 'subAreaId', 'compoundName'});
    expectRequired(['cityId', 'areaId'], ['subAreaId', 'compoundName']);
  });

  test('خطوة بيانات الوحدة', () {
    expect(names(3), [
      'unitAreaMin',
      'unitAreaMax',
      'floor',
      'unitView',
      'finishingStatus',
      'deliveryStatus',
      'rooms',
      'bathRooms',
      'otherAccessories',
      'notes',
    ]);
    expectRequired(
      [
        'unitAreaMin',
        'unitAreaMax',
        'floor',
        'finishingStatus',
        'deliveryStatus',
        'rooms',
        'bathRooms',
      ],
      ['unitView', 'otherAccessories', 'notes'],
    );
  });

  test('خطوة المالية', () {
    expect(names(4), ['averageUnitPriceMin', 'averageUnitPriceMax', 'paymentMethod']);
    expectRequired(['averageUnitPriceMin', 'averageUnitPriceMax'], ['paymentMethod']);
  });

  test('الحالات التانية ما اتأثرتش: الوحدات الإدارية برايمري لسه زي ما هي', () {
    final adminUnits = configs
        .firstWhere((c) => c.key == 'primary_inside_compound_purchasing_administrative_units')
        .inputs;
    expect(adminUnits.map((i) => i.name), contains('unitPriceSuggestions'));
  });
}
