import 'package:easy_deal/features/create_request/data/stepper_config/sell_outside_config_service.dart';
import 'package:easy_deal/features/create_request/presentation/view_model/create_request_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

/// المواصفة الحرفية لحالة: شراء بيع خارج الكمبوند / بيع / دوبلكس.
/// الترتيب هنا هو ترتيب الظهور الفعلي في النموذج.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const configKey = 'purchase_sell_outside_compound_sell_duplexes';
  const requiredUnitFields = [
    'buildingNumber',
    'unitNumber',
    'floor',
    'unitArea',
    'rooms',
    'bathRooms',
    'unitFacing',
    'unitView',
    'finishingStatus',
    'deliveryStatus',
    'legalStatus',
  ];

  final allInputs = SellOutsideCompoundConfigService()
      .getInputConfigs()
      .firstWhere((c) => c.key == configKey)
      .inputs;

  List<String> names(int step) =>
      allInputs.where((i) => i.step == step).map((i) => i.name).toList();

  List<String> required(int step) => allInputs
      .where((i) => i.step == step && i.required)
      .map((i) => i.name)
      .toList();

  CreateRequestCubit cubitAt(int step) => CreateRequestCubit(null)
    ..selectedSpecializationValue = 'purchase_sell_outside_compound'
    ..selectedDealTypeValue = 'sell'
    ..selectedUnitTypeValue = 'duplexes'
    ..currentStepNumber = step;

  test('خطوة الموقع: رابط الخريطة اختياري', () {
    expect(names(2), ['cityId', 'areaId', 'subAreaId', 'detailedAddress', 'addressLink']);
    expect(required(2), ['cityId', 'areaId', 'detailedAddress']);
  });

  test('خطوة بيانات الوحدة', () {
    expect(names(3), [
      ...requiredUnitFields.take(6),
      'gardenArea',
      ...requiredUnitFields.skip(6),
      'otherAccessories',
      'notes',
    ]);
    expect(required(3), requiredUnitFields);
  });

  test('كل القوايم فيها خيارات', () {
    for (final name in ['floor', 'unitFacing', 'unitView', 'finishingStatus', 'deliveryStatus', 'legalStatus', 'paymentMethod']) {
      expect(allInputs.singleWhere((i) => i.name == name).options, isNotEmpty, reason: name);
    }
  });

  test('الحقول الاجبارية بتوقف الانتقال من خطوة بيانات الوحدة', () {
    final cubit = cubitAt(3);
    expect(cubit.validateCurrentStep(), isFalse);
    expect(cubit.formErrors.keys.toSet(), requiredUnitFields.toSet());

    for (final name in requiredUnitFields) {
      cubit.formValues[name] = '1';
    }
    expect(cubit.validateCurrentStep(), isTrue);
  });

  test('خطوة الصور: كلها اختيارية وبدون فيديو', () {
    expect(names(4), ['mainImage', 'unitInMasterPlanImage', 'galleryImages']);
    expect(required(4), isEmpty);
  });

  test('خطوة المالية: نظام السداد اجباري', () {
    expect(names(5), ['paymentMethod', 'cashPrice', 'installmentPrice']);
    final cubit = cubitAt(5);
    expect(cubit.totalSteps, 5);
    expect(cubit.validateCurrentStep(), isFalse);
    expect(cubit.formErrors.keys, ['paymentMethod']);
  });

  const pricesByMethod = {
    'cash': ['cashPrice'],
    'installment': ['installmentPrice'],
    'all_of_the_above_are_suitable': ['cashPrice', 'installmentPrice'],
  };
  for (final entry in pricesByMethod.entries) {
    test('نظام السداد ${entry.key} بيطلب السعر الظاهر بس', () {
      final cubit = cubitAt(5)..formValues['paymentMethod'] = entry.key;
      expect(cubit.shouldShowCashPrice, entry.value.contains('cashPrice'));
      expect(cubit.shouldShowInstallmentPrice, entry.value.contains('installmentPrice'));
      expect(cubit.validateCurrentStep(), isFalse);
      expect(cubit.formErrors.keys.toList(), entry.value);

      for (final name in entry.value) {
        cubit.formValues[name] = '1000';
      }
      expect(cubit.validateCurrentStep(), isTrue);
      expect(cubit.isCurrentStepComplete(), isTrue);
    });
  }
}
