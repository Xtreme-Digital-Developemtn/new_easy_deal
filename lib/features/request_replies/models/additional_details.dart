import 'json_read.dart';

/// الحقول الإضافية للوحدة. أسماؤها هي نفس أسماء حقول `Unit` تقريبًا، لأن
/// الـAPI بيحفظ نفس الحقل مرة في الجذر ومرة جوه `additionalDetails` على حسب
/// الشاشة اللي ضافت الوحدة — فبنستخدمها كـfallback دايمًا.
class AdditionalDetails {
  const AdditionalDetails({
    this.projectName,
    this.developerName,
    this.floorNumber,
    this.buildingArea,
    this.groundArea,
    this.gardenArea,
    this.terraceArea,
    this.numberOfFloors,
    this.unitFacing,
    this.legalStatus,
    this.view,
    this.raw = const {},
  });

  final String? projectName;
  final String? developerName;
  final String? floorNumber;
  final num? buildingArea;
  final num? groundArea;
  final num? gardenArea;
  final num? terraceArea;
  final num? numberOfFloors;
  final String? unitFacing;
  final String? legalStatus;
  final String? view;

  /// الـjson زي ما جه، عشان أي حقل إضافي مش معرّف فوق يتقرا بـ[getField]
  /// من غير ما نضطر نضيف كل حقل يدوي.
  final Map<String, dynamic> raw;

  factory AdditionalDetails.fromJson(Map<String, dynamic> json) =>
      AdditionalDetails(
        projectName: JsonRead.text(json, 'projectName'),
        developerName: JsonRead.text(json, 'developerName'),
        floorNumber: JsonRead.text(json, 'floorNumber'),
        buildingArea: JsonRead.number(json, 'buildingArea'),
        groundArea: JsonRead.number(json, 'groundArea'),
        gardenArea: JsonRead.number(json, 'gardenArea'),
        terraceArea: JsonRead.number(json, 'terraceArea'),
        numberOfFloors: JsonRead.number(json, 'numberOfFloors'),
        unitFacing: JsonRead.text(json, 'unitFacing'),
        legalStatus: JsonRead.text(json, 'legalStatus'),
        view: JsonRead.text(json, 'view'),
        raw: Map<String, dynamic>.from(json),
      );

  /// الحقول المعرّفة typed — عشان [getField] تشتغل على الإنشاء المباشر.
  Object? _typedField(String field) => switch (field) {
    'projectName' => projectName,
    'developerName' => developerName,
    'floorNumber' => floorNumber,
    'buildingArea' => buildingArea,
    'groundArea' => groundArea,
    'gardenArea' => gardenArea,
    'terraceArea' => terraceArea,
    'numberOfFloors' => numberOfFloors,
    'unitFacing' => unitFacing,
    'legalStatus' => legalStatus,
    'view' => view,
    _ => null,
  };

  /// قيمة أي حقل بالاسم، بصيغته الأصلية أو snake_case.
  Object? getField(String field) =>
      _typedField(field) ?? JsonRead.value(raw, field);

  Map<String, dynamic> toJson() => Map<String, dynamic>.from(raw);
}
