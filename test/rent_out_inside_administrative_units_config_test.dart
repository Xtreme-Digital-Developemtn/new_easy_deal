import 'package:easy_deal/features/create_request/data/stepper_config/input_config_model.dart';
import 'package:easy_deal/features/create_request/data/stepper_config/rental_config_service.dart';
import 'package:easy_deal/features/create_request/presentation/view_model/create_request_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

/// المواصفة الحرفية لحالة: إيجارات داخل الكمبوند / تأجير / وحدة إدارية.
/// الترتيب هنا هو ترتيب الظهور الفعلي في النموذج.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const configKey = 'rentals_inside_compound_rent_out_administrative_units';
  final configs = RentalConfigService().getInputConfigs();
  final allInputs = configs.firstWhere((c) => c.key == configKey).inputs;

  List<String> names(int step) =>
      allInputs.where((i) => i.step == step).map((i) => i.name).toList();

  List<String> required(int step) => allInputs
      .where((i) => i.step == step && i.required)
      .map((i) => i.name)
      .toList();

  InputConfig field(String name) => allInputs.firstWhere((i) => i.name == name);

  CreateRequestCubit cubitFor(String unitType) => CreateRequestCubit(null)
    ..selectedSpecializationValue = 'rentals_inside_compound'
    ..selectedDealTypeValue = 'rent_out'
    ..selectedUnitTypeValue = unitType;

  test('خطوة الموقع', () {
    expect(names(2), [
      'cityId',
      'areaId',
      'subAreaId',
      'compoundName',
      'detailedAddress',
      'addressLink',
      'mallName',
    ]);
    expect(required(2), ['cityId', 'areaId', 'compoundName', 'detailedAddress', 'mallName']);
  });

  test('خطوة بيانات الوحدة', () {
    const requiredFields = [
      'unitNumber',
      'buildingNumber',
      'floor',
      'bathRooms',
      'rooms',
      'unitArea',
      'unitView',
      'furnishingStatus',
      'finishingStatus',
    ];
    expect(names(3), [...requiredFields, 'otherAccessories', 'notes']);
    expect(required(3), requiredFields);
    expect(field('notes').label, 'Notes', reason: 'ملاحظات مش وصف العقار');
  });

  test('خطوة الصور: الرئيسية والمعرض والماستر بلان بدون فيديو', () {
    expect(names(4), ['mainImage', 'galleryImages', 'unitInMasterPlanImage']);
    expect(required(4), isEmpty);
  });

  test('خطوة المالية', () {
    expect(names(5), [
      'unitPrice',
      'rentRecurrence',
      'requiredInsurance',
      'requiredInsuranceValue',
      'otherExpenses',
    ]);
    expect(required(5), ['unitPrice', 'rentRecurrence']);
  });

  test('الحقول الاجبارية بتوقف الانتقال من خطوة بيانات الوحدة', () {
    final cubit = cubitFor('administrative_units')..currentStepNumber = 3;
    expect(cubit.validateCurrentStep(), isFalse);
    expect(cubit.formErrors.keys.toSet(), required(3).toSet());

    for (final name in required(3)) {
      cubit.formValues[name] = '1';
    }
    expect(cubit.validateCurrentStep(), isTrue);
  });

  test('قيمة التأمين بتظهر مع المبلغ الثابت بس', () {
    final cubit = cubitFor('administrative_units');
    expect(cubit.shouldShowRequiredInsuranceValue, isFalse);
    cubit.formValues['requiredInsurance'] = 'one_month';
    expect(cubit.shouldShowRequiredInsuranceValue, isFalse);
    cubit.formValues['requiredInsurance'] = 'fixed_amount';
    expect(cubit.shouldShowRequiredInsuranceValue, isTrue);
  });

  test('الحالات التانية ما اتأثرتش: العيادة الطبية لسه زي ما هي', () {
    final clinics = configs
        .firstWhere((c) => c.key == 'rentals_inside_compound_rent_out_medical_clinics')
        .inputs;
    expect(clinics.first.name, 'mallName');
    expect(clinics.map((i) => i.name), containsAll(['floorNumber', 'video']));
    expect(cubitFor('medical_clinics').shouldShowRequiredInsuranceValue, isTrue);
  });
}
