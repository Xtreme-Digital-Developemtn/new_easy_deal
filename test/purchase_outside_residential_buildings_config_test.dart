import 'package:easy_deal/features/create_request/data/stepper_config/purchase_outside_config_service.dart';
import 'package:easy_deal/features/create_request/presentation/view_model/create_request_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

/// المواصفة الحرفية لحالة: شراء بيع خارج الكمبوند / شراء / عمارة سكنية.
/// الترتيب هنا هو ترتيب الظهور الفعلي في النموذج.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const configKey = 'purchase_sell_outside_compound_purchasing_residential_buildings';
  const unitFields = [
    'groundAreaMin',
    'groundAreaMax',
    'buildingAreaMin',
    'buildingAreaMax',
    'buildingLayoutStatus',
    'unitDesign',
    'finishingStatus',
    'unitView',
    'unitDescription',
    'otherAccessories',
    'notes',
  ];
  const requiredUnitFields = [
    'groundAreaMin',
    'groundAreaMax',
    'buildingLayoutStatus',
    'unitDesign',
    'finishingStatus',
    'unitDescription',
  ];
  const financialFields = ['paymentMethod', 'averageUnitPriceMin', 'averageUnitPriceMax'];

  final configs = PurchaseOutsideCompoundConfigService().getInputConfigs();
  final allInputs = configs.firstWhere((c) => c.key == configKey).inputs;

  List<String> names(int step) =>
      allInputs.where((i) => i.step == step).map((i) => i.name).toList();

  List<String> required(int step) => allInputs
      .where((i) => i.step == step && i.required)
      .map((i) => i.name)
      .toList();

  CreateRequestCubit cubitAt(int step) => CreateRequestCubit(null)
    ..selectedSpecializationValue = 'purchase_sell_outside_compound'
    ..selectedDealTypeValue = 'purchasing'
    ..selectedUnitTypeValue = 'residential_buildings'
    ..currentStepNumber = step;

  test('خطوة الموقع', () {
    expect(names(2), ['cityId', 'areaId', 'subAreaId']);
    expect(required(2), ['cityId', 'areaId']);
  });

  test('خطوة بيانات الوحدة', () {
    expect(names(3), unitFields);
    expect(required(3), requiredUnitFields);
  });

  test('الخطوة الرابعة هي المالية ومفيش خطوة صور', () {
    final cubit = cubitAt(4);
    expect(cubit.totalSteps, 4);
    expect(cubit.currentStepInputs.map((i) => i.name), financialFields);
    expect(required(4), financialFields);
  });

  for (final entry in {3: requiredUnitFields, 4: financialFields}.entries) {
    test('الحقول الاجبارية بتوقف الانتقال من الخطوة ${entry.key}', () {
      final cubit = cubitAt(entry.key);
      expect(cubit.validateCurrentStep(), isFalse);
      expect(cubit.formErrors.keys.toSet(), entry.value.toSet());

      for (final name in entry.value) {
        cubit.formValues[name] = '1';
      }
      expect(cubit.validateCurrentStep(), isTrue);
    });
  }

  test('الحالات التانية ما اتأثرتش: الوحدة الإدارية لسه زي ما هي', () {
    final administrativeUnits = configs
        .firstWhere((c) => c.key == 'purchase_sell_outside_compound_purchasing_administrative_units')
        .inputs;
    expect(administrativeUnits.map((i) => i.name),
        containsAll(['locationSuggestions', 'areaSuggestions']));
    expect(administrativeUnits.where((i) => i.name == 'paymentMethod').single.step, 5);
  });
}
