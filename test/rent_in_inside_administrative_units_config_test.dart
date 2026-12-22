import 'package:easy_deal/features/create_request/data/stepper_config/rental_config_service.dart';
import 'package:easy_deal/features/create_request/presentation/view_model/create_request_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

/// المواصفة الحرفية لحالة: إيجارات داخل الكمبوند / استئجار / وحدة إدارية.
/// الترتيب هنا هو ترتيب الظهور الفعلي في النموذج.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const configKey = 'rentals_inside_compound_rent_in_administrative_units';
  const requiredUnitFields = [
    'floor',
    'unitAreaMin',
    'unitAreaMax',
    'unitView',
    'finishingStatus',
    'furnishingStatus',
  ];
  const financialFields = ['averageUnitPriceMin', 'averageUnitPriceMax', 'rentRecurrence'];

  final configs = RentalConfigService().getInputConfigs();
  final allInputs = configs.firstWhere((c) => c.key == configKey).inputs;

  List<String> names(int step) =>
      allInputs.where((i) => i.step == step).map((i) => i.name).toList();

  List<String> required(int step) => allInputs
      .where((i) => i.step == step && i.required)
      .map((i) => i.name)
      .toList();

  String label(String name) => allInputs.firstWhere((i) => i.name == name).label;

  CreateRequestCubit cubitAt(int step) => CreateRequestCubit(null)
    ..selectedSpecializationValue = 'rentals_inside_compound'
    ..selectedDealTypeValue = 'rent_in'
    ..selectedUnitTypeValue = 'administrative_units'
    ..currentStepNumber = step;

  test('خطوة الموقع', () {
    expect(names(2), ['cityId', 'areaId', 'subAreaId', 'compoundName']);
    expect(required(2), ['cityId', 'areaId', 'compoundName']);
  });

  test('خطوة بيانات الوحدة', () {
    expect(names(3), [...requiredUnitFields, 'otherAccessories', 'notes']);
    expect(required(3), requiredUnitFields);
    expect(label('notes'), 'Notes');
  });

  test('الخطوة الرابعة هي المالية ومفيش خطوة صور', () {
    final cubit = cubitAt(4);
    expect(cubit.totalSteps, 4);
    expect(cubit.currentStepInputs.map((i) => i.name), financialFields);
    expect(names(4), isEmpty);
    expect(required(5), financialFields);
    expect(label('rentRecurrence'), 'rentFrequency');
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

  test('الحالات التانية ما اتأثرتش: العيادة الطبية لسه زي ما هي', () {
    final clinics = configs
        .firstWhere((c) => c.key == 'rentals_inside_compound_rent_in_medical_clinics')
        .inputs;
    expect(clinics.first.label, 'Preferred Compound Name');
    expect(clinics.map((i) => i.name), contains('detailedAddress'));
  });
}
