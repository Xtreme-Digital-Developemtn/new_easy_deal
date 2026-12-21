import 'package:easy_deal/features/create_request/data/stepper_config/input_config_model.dart';
import 'package:easy_deal/features/create_request/data/stepper_config/sell_config_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// المواصفة الحرفية لحالة: ريسيل داخل الكمبوند / بيع / شاليه مصيفي.
/// الترتيب هنا هو ترتيب الظهور الفعلي في النموذج.
void main() {
  const configKey = 'resale_inside_compound_sell_chalets';
  final allInputs = SellConfigService()
      .getInputConfigs()
      .firstWhere((c) => c.key == configKey)
      .inputs;

  List<String> names(int step) => allInputs
      .where((i) => i.step == step)
      .map((i) => i.name)
      .toList();

  InputConfig field(String name) =>
      allInputs.firstWhere((i) => i.name == name);

  test('خطوة الموقع: المدينة، المنطقة، المنطقة الفرعية، الكمبوند، العنوان، الرابط، التشغيل، المنفذ', () {
    expect(
      names(2),
      [
        'cityId',
        'areaId',
        'subAreaId',
        'compoundName',
        'detailedAddress',
        'addressLink',
        'projectManagement',
        'projectConstructor',
      ],
    );
    for (final name in ['cityId', 'areaId', 'compoundName', 'detailedAddress']) {
      expect(field(name).required, isTrue, reason: '$name اجباري');
    }
    for (final name in ['subAreaId', 'addressLink', 'projectManagement', 'projectConstructor']) {
      expect(field(name).required, isFalse, reason: '$name مش اجباري');
    }
    expect(field('addressLink').type, InputFieldType.url);
  });

  test('خطوة بيانات الوحدة: الترتيب والحقول الإجبارية مطابقان للمواصفة', () {
    expect(
      names(3),
      [
        'villageName',
        'subUnitType',
        'unitNumber',
        'buildingNumber',
        'unitArea',
        'floor',
        'unitView',
        'unitFacing',
        'rooms',
        'bathRooms',
        'finishingStatus',
        'deliveryStatus',
        'furnishingStatus',
        'financialStatus',
        'otherAccessories',
        'notes',
      ],
    );
    for (final name in [
      'villageName',
      'unitNumber',
      'buildingNumber',
      'unitArea',
      'floor',
      'rooms',
      'bathRooms',
      'finishingStatus',
      'deliveryStatus',
      'furnishingStatus',
      'financialStatus',
    ]) {
      expect(field(name).required, isTrue, reason: '$name اجباري');
    }
    for (final name in ['subUnitType', 'unitView', 'unitFacing', 'otherAccessories', 'notes']) {
      expect(field(name).required, isFalse, reason: '$name مش اجباري');
    }
  });

  test('أنواع الوحدة الفرعية: شقق + دوبلكس + استديو + بنت هاوس + اي فيلا', () {
    expect(
      field('subUnitType').options!.map((o) => o.value).toList(),
      ['apartments', 'duplex', 'studio', 'penthouse', 'i_villa'],
    );
  });

  test('الحقول الإضافية غير مطلوبة في الحالة دي', () {
    for (final name in ['floorNumber', 'deliveryDate', 'video', 'unitPriceSuggestions']) {
      expect(
        allInputs.any((i) => i.name == name),
        isFalse,
        reason: '$name مش في المواصفة',
      );
    }
  });

  test('خطوة الصور: الرئيسية، الماستر بلان، المعرض فقط', () {
    expect(
      names(4),
      ['mainImage', 'unitInMasterPlanImage', 'galleryImages'],
    );
    expect(field('mainImage').label, 'الصورة الريئيسية');
    expect(field('unitInMasterPlanImage').label, 'رفع صورة الماستر بلان');
    expect(field('galleryImages').label, 'صور المعرض (صورة البيان المالي ان وجد)');
  });

  test('خطوة السداد: النظام ثم كاش/تقسيط ثم الأوفر في الآخر', () {
    expect(
      names(5),
      ['paymentMethod', 'cashPrice', 'installmentPrice', 'requestedOver'],
    );
    expect(field('paymentMethod').required, isTrue);
    expect(field('requestedOver').required, isFalse);
    expect(
      field('paymentMethod').options!.map((o) => o.value).toList(),
      ['cash', 'installment', 'all_of_the_above_are_suitable'],
    );
  });
}
