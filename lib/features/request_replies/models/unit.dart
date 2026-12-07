import 'additional_details.dart';
import 'broker.dart';
import 'json_read.dart';
import 'reply_log_entry.dart';

/// وحدة عقارية جوه رد على طلب.
///
/// كل الحقول nullable لأن الـAPI بيرجّع حقول مختلفة على حسب نوع الوحدة
/// (وحدة مطوّر، وحدة وسيط، أرض...) ومفيش حقل مضمون غير [id].
class Unit {
  const Unit({
    required this.id,
    this.ownerName,
    this.ownerPhone,
    this.detailedAddress,
    this.buildingNumber,
    this.unitNumber,
    this.phaseNo,
    this.projectName,
    this.developerName,
    this.modelCode,
    this.compoundType,
    this.status,
    this.finishingType,
    this.floor,
    this.floorNumber,
    this.type,
    this.subUnitType,
    this.unitOperation,
    this.deliveryStatus,
    this.view,
    this.paymentSystem,
    this.unitArea,
    this.numberOfRooms,
    this.numberOfBathrooms,
    this.pricePerMeterInCash,
    this.pricePerMeterInInstallment,
    this.totalPriceInCash,
    this.totalPriceInInstallment,
    this.diagram,
    this.locationInMasterPlan,
    this.compoundName,
    this.villageName,
    this.city,
    this.area,
    this.subArea,
    this.broker,
    this.additionalDetails,
    this.replyLog = const [],
    this.raw = const {},
  });

  final int id;

  // --- بيانات حساسة: مش بتظهر لكل الأدوار، شوف UnitDisplay ---
  final String? ownerName;
  final String? ownerPhone;
  final String? detailedAddress;
  final String? buildingNumber;
  final String? unitNumber;
  final String? phaseNo;
  final String? projectName;
  final String? developerName;

  /// وجوده (مع عدم وجود وسيط) معناه إن دي وحدة مطوّر.
  final String? modelCode;

  final String? compoundType; // inside_compound | outside_compound | village
  final String? status; // sold | available | new | reserved
  final String? finishingType;
  final String? floor;
  final String? floorNumber;
  final String? type;
  final String? subUnitType;
  final String? unitOperation;
  final String? deliveryStatus;
  final String? view;
  final String? paymentSystem;

  final num? unitArea;
  final num? numberOfRooms;
  final num? numberOfBathrooms;
  final num? pricePerMeterInCash;
  final num? pricePerMeterInInstallment;
  final num? totalPriceInCash;
  final num? totalPriceInInstallment;

  final String? diagram;
  final String? locationInMasterPlan;
  final String? compoundName;
  final String? villageName;

  /// `{id, name_ar, name_en}` زي ما جت من الـAPI.
  final Map<String, dynamic>? city;
  final Map<String, dynamic>? area;
  final Map<String, dynamic>? subArea;

  /// ممكن تكون `null` بالكامل (وحدة مطوّر) — كل وصول لها لازم يكون بـ`?.`
  final Broker? broker;

  final AdditionalDetails? additionalDetails;
  final List<ReplyLogEntry> replyLog;

  /// الـjson زي ما جه، عشان [getField] تقرا أي حقل وصفي مش معرّف فوق.
  final Map<String, dynamic> raw;

  factory Unit.fromJson(Map<String, dynamic> json) {
    final extra = JsonRead.map(json, 'additionalDetails');
    final brokerJson = JsonRead.map(json, 'broker');
    return Unit(
      // الـAPI بيرجّع الـid دايمًا؛ والـ0 هنا fallback دفاعي بس.
      id: JsonRead.integer(json, 'id') ?? 0,
      ownerName: JsonRead.text(json, 'ownerName'),
      ownerPhone: JsonRead.text(json, 'ownerPhone'),
      detailedAddress: JsonRead.text(json, 'detailedAddress'),
      buildingNumber: JsonRead.text(json, 'buildingNumber'),
      unitNumber: JsonRead.text(json, 'unitNumber'),
      phaseNo: JsonRead.text(json, 'phaseNo'),
      projectName: JsonRead.text(json, 'projectName'),
      developerName: JsonRead.text(json, 'developerName'),
      modelCode: JsonRead.text(json, 'modelCode'),
      compoundType: JsonRead.text(json, 'compoundType'),
      status: JsonRead.text(json, 'status'),
      finishingType: JsonRead.text(json, 'finishingType'),
      floor: JsonRead.text(json, 'floor'),
      floorNumber: JsonRead.text(json, 'floorNumber'),
      type: JsonRead.text(json, 'type'),
      subUnitType: JsonRead.text(json, 'subUnitType'),
      unitOperation: JsonRead.text(json, 'unitOperation'),
      deliveryStatus: JsonRead.text(json, 'deliveryStatus'),
      view: JsonRead.text(json, 'view'),
      paymentSystem: JsonRead.text(json, 'paymentSystem'),
      unitArea: JsonRead.number(json, 'unitArea'),
      numberOfRooms: JsonRead.number(json, 'numberOfRooms'),
      numberOfBathrooms: JsonRead.number(json, 'numberOfBathrooms'),
      pricePerMeterInCash: JsonRead.number(json, 'pricePerMeterInCash'),
      pricePerMeterInInstallment: JsonRead.number(
        json,
        'pricePerMeterInInstallment',
      ),
      totalPriceInCash: JsonRead.number(json, 'totalPriceInCash'),
      totalPriceInInstallment: JsonRead.number(json, 'totalPriceInInstallment'),
      diagram: JsonRead.text(json, 'diagram'),
      locationInMasterPlan: JsonRead.text(json, 'locationInMasterPlan'),
      compoundName: JsonRead.text(json, 'compoundName'),
      villageName: JsonRead.text(json, 'villageName'),
      city: JsonRead.map(json, 'city'),
      area: JsonRead.map(json, 'area'),
      subArea: JsonRead.map(json, 'subArea'),
      broker: brokerJson == null ? null : Broker.fromJson(brokerJson),
      additionalDetails: extra == null
          ? null
          : AdditionalDetails.fromJson(extra),
      replyLog: JsonRead.maps(
        json,
        'replyLog',
      ).map(ReplyLogEntry.fromJson).toList(growable: false),
      raw: Map<String, dynamic>.from(json),
    );
  }

  /// قيمة الحقول المعرّفة كأعضاء typed في الكلاس — عشان [getField]
  /// تشتغل كمان على الوحدات المُنشأة مباشرة (`Unit(...)`) من غير json.
  Object? _typedField(String field) => switch (_camelize(field)) {
    'id' => id,
    'ownerName' => ownerName,
    'ownerPhone' => ownerPhone,
    'detailedAddress' => detailedAddress,
    'buildingNumber' => buildingNumber,
    'unitNumber' => unitNumber,
    'phaseNo' => phaseNo,
    'projectName' => projectName,
    'developerName' => developerName,
    'modelCode' => modelCode,
    'compoundType' => compoundType,
    'status' => status,
    'finishingType' => finishingType,
    'floor' => floor,
    'floorNumber' => floorNumber,
    'type' => type,
    'subUnitType' => subUnitType,
    'unitOperation' => unitOperation,
    'deliveryStatus' => deliveryStatus,
    'view' => view,
    'paymentSystem' => paymentSystem,
    'unitArea' => unitArea,
    'numberOfRooms' => numberOfRooms,
    'numberOfBathrooms' => numberOfBathrooms,
    'pricePerMeterInCash' => pricePerMeterInCash,
    'pricePerMeterInInstallment' => pricePerMeterInInstallment,
    'totalPriceInCash' => totalPriceInCash,
    'totalPriceInInstallment' => totalPriceInInstallment,
    'diagram' => diagram,
    'locationInMasterPlan' => locationInMasterPlan,
    'compoundName' => compoundName,
    'villageName' => villageName,
    'city' => city,
    'area' => area,
    'subArea' => subArea,
    'broker' => broker,
    'additionalDetails' => additionalDetails,
    'replyLog' => replyLog,
    _ => null,
  };

  /// `total_price_in_cash` -> `totalPriceInCash` (الحقل جاي camelCase أصلًا).
  static String _camelize(String field) {
    if (!field.contains('_')) return field;
    final parts = field.split('_').where((part) => part.isNotEmpty);
    return parts.indexed.map((entry) {
      final part = entry.$2;
      return entry.$1 == 0 ? part : part[0].toUpperCase() + part.substring(1);
    }).join();
  }

  /// قيمة أي حقل بالاسم من جذر الوحدة (typed أو من الـjson بصيغته
  /// الأصلية أو snake_case).
  ///
  /// بترجّع `null` بس لو الحقل مش موجود — `0` و`false` بترجع زي ما هي.
  Object? getField(String field) =>
      _typedField(field) ?? JsonRead.value(raw, field);

  /// نفس [getField] بس مع الـfallback على `additionalDetails`:
  /// نفس الحقل ممكن يتحفظ في الجذر أو جوه الإضافات على حسب الشاشة.
  Object? resolveField(String field) =>
      getField(field) ?? additionalDetails?.getField(field);

  /// اسم المدينة/المنطقة باللغة الحالية.
  String? cityName(bool isArabic) => JsonRead.localizedName(city, isArabic);
  String? areaName(bool isArabic) => JsonRead.localizedName(area, isArabic);
  String? subAreaName(bool isArabic) =>
      JsonRead.localizedName(subArea, isArabic);

  Map<String, dynamic> toJson() => Map<String, dynamic>.from(raw);
}
