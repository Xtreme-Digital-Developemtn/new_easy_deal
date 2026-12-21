import 'package:easy_deal/features/create_request/data/stepper_config/input_config_model.dart';
import 'package:easy_deal/features/create_request/data/stepper_config/purchasing_config_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// المواصفة الحرفية لحالة: برايمري داخل الكمبوند / شراء / ستاند الون فيلا.
void main() {
  const configKey = 'primary_inside_compound_purchasing_standalone_villas';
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
      'groundAreaMin',
      'groundAreaMax',
      'buildingAreaMin',
      'buildingAreaMax',
      'numberOfFloors',
      'rooms',
      'bathRooms',
      'unitView',
      'finishingStatus',
      'deliveryStatus',
      'otherAccessories',
      'notes',
    ]);
    expectRequired(
      [
        'groundAreaMin',
        'groundAreaMax',
        'buildingAreaMin',
        'buildingAreaMax',
        'rooms',
        'bathRooms',
        'finishingStatus',
        'deliveryStatus',
      ],
      ['numberOfFloors', 'unitView', 'otherAccessories', 'notes'],
    );
  });

  test('خطوة المالية', () {
    expect(names(4), ['averageUnitPriceMin', 'averageUnitPriceMax', 'paymentMethod']);
    expectRequired(['averageUnitPriceMin', 'averageUnitPriceMax'], ['paymentMethod']);
  });

  test('الحالات التانية ما اتأثرتش: تاون هاوس برايمري لسه زي ما هو', () {
    final townHouses = configs
        .firstWhere((c) => c.key == 'primary_inside_compound_purchasing_town_houses')
        .inputs;
    expect(townHouses.map((i) => i.name), contains('areaSuggestions'));
    expect(townHouses.map((i) => i.name), contains('buildingAreaSuggestions'));
  });
}
