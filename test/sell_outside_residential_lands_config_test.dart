import 'package:easy_deal/features/create_request/data/stepper_config/input_config_model.dart';
import 'package:easy_deal/features/create_request/data/stepper_config/sell_outside_config_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// المواصفة الحرفية لحالة: شراء بيع خارج الكمبوند / بيع / ارض سكنية.
/// الترتيب هنا هو ترتيب الظهور الفعلي في النموذج.
void main() {
  const configKey = 'purchase_sell_outside_compound_sell_residential_lands';
  final configs = SellOutsideCompoundConfigService().getInputConfigs();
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
  });

  test('خطوة بيانات الأرض', () {
    expect(names(3), [
      'buildingNumber',
      'groundArea',
      'buildingArea',
      'buildingLayoutStatus',
      'buildingLicense',
      'buildingDeadline',
      'unitView',
      'unitDescription',
      'deliveryStatus',
      'otherAccessories',
      'notes',
    ]);
    expectRequired(
      [
        'buildingNumber',
        'buildingLayoutStatus',
        'buildingLicense',
        'buildingDeadline',
        'unitView',
        'unitDescription',
        'deliveryStatus',
      ],
      ['groundArea', 'buildingArea', 'otherAccessories', 'notes'],
    );
  });

  test('رخصة البناء: توجد رخصة بناء / لا توجد رخصة بناء', () {
    final options = field('buildingLicense').options!;
    expect(options.map((o) => o.key), ['Building License Available', 'No Building License']);
    expect(options.map((o) => o.value), ['Permit_Available', 'No_Permit']);
  });

  test('خطوة الصور: رئيسية + ماستر بلان + معرض، بدون فيديو', () {
    expect(names(4), ['mainImage', 'unitInMasterPlanImage', 'galleryImages']);
  });

  test('خطوة المالية', () {
    expect(names(5), ['paymentMethod', 'cashPrice', 'installmentPrice', 'financialStatus']);
    expectRequired(['paymentMethod', 'financialStatus'], []);
  });

  test('الحالات التانية ما اتأثرتش: أرض إدارية تجارية لسه زي ما هي', () {
    final other = configs
        .firstWhere((c) => c.key == 'purchase_sell_outside_compound_sell_commercial_administrative_lands')
        .inputs
        .map((i) => i.name)
        .toList();
    expect(other, contains('unitPriceSuggestions'));
    expect(other, contains('video'));
  });
}
