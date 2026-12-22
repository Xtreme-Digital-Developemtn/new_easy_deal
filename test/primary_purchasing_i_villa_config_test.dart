import 'package:easy_deal/features/create_request/data/stepper_config/purchasing_config_service.dart';
import 'package:easy_deal/features/create_request/presentation/view_model/create_request_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

/// المواصفة الحرفية لحالة: برايمري داخل الكمبوند / شراء / اي فيلا.
/// الترتيب هنا هو ترتيب الظهور الفعلي في النموذج.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const configKey = 'primary_inside_compound_purchasing_i_villa';
  const unitFields = [
    'unitAreaMin',
    'unitAreaMax',
    'numberOfFloors',
    'rooms',
    'bathRooms',
    'unitView',
    'finishingStatus',
    'deliveryStatus',
    'otherAccessories',
    'notes',
  ];
  const optionalUnitFields = ['numberOfFloors', 'otherAccessories', 'notes'];
  final requiredUnitFields =
      unitFields.where((name) => !optionalUnitFields.contains(name)).toList();
  const financialFields = ['averageUnitPriceMin', 'averageUnitPriceMax', 'paymentMethod'];

  final configs = PurchasingConfigService(isClientCallback: () => true).getInputConfigs();
  final allInputs = configs.firstWhere((c) => c.key == configKey).inputs;

  List<String> names(int step) =>
      allInputs.where((i) => i.step == step).map((i) => i.name).toList();

  List<String> required(int step) => allInputs
      .where((i) => i.step == step && i.required)
      .map((i) => i.name)
      .toList();

  CreateRequestCubit cubitAt(int step) => CreateRequestCubit(null)
    ..selectedSpecializationValue = 'primary_inside_compound'
    ..selectedDealTypeValue = 'purchasing'
    ..selectedUnitTypeValue = 'i_villa'
    ..currentStepNumber = step;

  test('خطوة الموقع', () {
    expect(names(2), ['cityId', 'areaId', 'subAreaId', 'compoundName']);
    expect(required(2), ['cityId', 'areaId', 'compoundName']);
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

  test('الحالات التانية ما اتأثرتش: نفس الوحدة في الريسيل لسه زي ما هي', () {
    final resale = configs
        .firstWhere((c) => c.key == 'resale_inside_compound_purchasing_i_villa')
        .inputs;
    expect(resale.first.name, 'compoundName');
    expect(resale.map((i) => i.name),
        containsAll(['locationSuggestions', 'areaSuggestions', 'unitPriceSuggestions']));
    expect(resale.where((i) => i.name == 'paymentMethod').single.step, 5);
  });
}
