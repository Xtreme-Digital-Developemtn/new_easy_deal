import 'package:easy_deal/lang/lang_keys.dart';

import '../models/reply_group.dart';
import '../models/unit.dart';
import 'unit_display.dart';

/// شكل عرض الخانة. القيمة النصية موجودة دايمًا في [ColumnDef.value]
/// (عشان الترتيب والاختبارات)، والـ[CellKind] بيحدد تتلف في chip ولا لأ.
enum CellKind { text, status, finishing, price, floor, diagram }

/// القيمة النصية للخانة. بتاخد [ReplyGroup] كمان لأن في أعمدة بتتقرا من
/// المجموعة (اسم الوسيط) مش من الوحدة.
typedef ColumnValue =
    String Function(Unit unit, UnitDisplay display, ReplyGroup group);

/// هل العمود ده مسموح للدور ده؟
///
/// ⚠️ لازم تتكتب **بالسماح** لا بالمنع: `role == 'developer'` مش
/// `role != 'broker'`. المنع معناه إن أي دور جديد يتضاف في الباك إند
/// يشوف البيانات من غير ما حد ياخد باله.
typedef RolePermission = bool Function(String role);

/// أسماء الأدوار بحالة أحرف موحّدة (lowercase) — المقارنة دايمًا بتبقى
/// على `CurrentUser.normalizedRole`.
class Roles {
  const Roles._();

  static const String client = 'client';
  static const String broker = 'broker';
  static const String developer = 'developer';
  static const String admin = 'admin';

  /// سماح صريح: المطوّر والأدمن بس.
  static bool developerOrAdmin(String role) =>
      role == developer || role == admin;

  static bool isClient(String role) => role == client;

  /// كل الأدوار ما عدا العميل — لأعمدة العمليات.
  static bool anyoneButClient(String role) => role != client;
}

/// تعريف عمود واحد: مفتاح الحقل، مفتاح الترجمة، صلاحيته، وقيمته.
class ColumnDef {
  const ColumnDef({
    required this.field,
    required this.labelKey,
    required this.value,
    this.kind = CellKind.text,
    this.sortable = true,
    this.allowedFor,
    this.width = 120,
    this.alwaysVisible = false,
    this.dataFields,
  });

  /// مفتاح الحقل في الـjson — بيُستخدم لفحص وجود البيانات وللترتيب.
  final String field;

  /// مفتاح ترجمة من [LangKeys].
  final String labelKey;

  final ColumnValue value;
  final CellKind kind;
  final bool sortable;

  /// `null` معناها مسموح لكل الأدوار.
  final RolePermission? allowedFor;

  final double width;

  /// عمود بيظهر دايمًا من غير فحص بيانات (زي اسم الطرف المقابل والحالة).
  ///
  /// العنوان والخلية بيتولدوا من نفس التعريف ده، فمستحيل يحصل عمود عنوانه
  /// ظاهر وخليته مخفية.
  final bool alwaysVisible;

  /// حقول بديلة لفحص وجود البيانات لما العمود بيجمع أكتر من حقل
  /// (مثلاً السعر = كاش أو تقسيط).
  final List<String>? dataFields;

  List<String> get _checkedFields => dataFields ?? [field];
}

/// فيه بيانات في العمود ده؟
///
/// ⚠️ لازم تتنده بـ**الوحدات المرئية بعد الفلترة**، مش بالبيانات الخام،
/// وإلا بتظهر أعمدة فاضية بعد تبديل الفلتر.
bool hasData(String field, List<Unit> visibleUnits) =>
    visibleUnits.any((unit) => _isPresent(unit.resolveField(field)));

/// `0` و`false` بيانات صحيحة ولازم تظهر العمود. النص الفاضي والمصفوفة
/// الفاضية لأ.
bool _isPresent(Object? value) {
  if (value == null) return false;
  if (value is String) return value.trim().isNotEmpty;
  if (value is Iterable) return value.isNotEmpty;
  if (value is Map) return value.isNotEmpty;
  return true;
}

/// الأعمدة الظاهرة فعلًا: فيها بيانات **و** مسموحة للدور الحالي.
///
/// بتتبنى **مرة واحدة** وتتستخدم للعنوان والصفوف مع بعض — ده اللي
/// بيمنع انزياح الأعمدة نهائيًا.
List<ColumnDef> visibleColumnsOf(
  List<ColumnDef> columns, {
  required String role,
  required List<Unit> visibleUnits,
}) => columns
    .where(
      (column) =>
          (column.allowedFor?.call(role) ?? true) &&
          (column.alwaysVisible ||
              column._checkedFields.any(
                (field) => hasData(field, visibleUnits),
              )),
    )
    .toList(growable: false);

/// مقارنة قيمتين للترتيب: الأرقام بترقميًا والنصوص أبجديًا، والقيم
/// المحجوبة/الناقصة (`-`) دايمًا في الآخر.
int compareCellValues(String a, String b) {
  final aEmpty = a == kHiddenValue;
  final bEmpty = b == kHiddenValue;
  if (aEmpty && bEmpty) return 0;
  if (aEmpty) return 1;
  if (bEmpty) return -1;

  final aNum = num.tryParse(a.replaceAll(',', ''));
  final bNum = num.tryParse(b.replaceAll(',', ''));
  if (aNum != null && bNum != null) return aNum.compareTo(bNum);

  return a.toLowerCase().compareTo(b.toLowerCase());
}

String _text(Object? value) {
  final text = value?.toString().trim();
  return (text == null || text.isEmpty) ? kHiddenValue : text;
}

/// الأعمدة الوصفية المشتركة بين الشاشتين — بيانات الوحدة اللي مش حساسة.
const List<ColumnDef> _descriptiveColumns = [
  ColumnDef(
    field: 'modelCode',
    labelKey: LangKeys.colUnitCode,
    width: 110,
    value: _modelCode,
  ),
  ColumnDef(
    field: 'unitOperation',
    labelKey: LangKeys.operationType,
    value: _unitOperation,
  ),
  ColumnDef(field: 'type', labelKey: LangKeys.unitType, value: _type),
  ColumnDef(field: 'subUnitType', labelKey: LangKeys.subType, value: _subType),
  ColumnDef(
    field: 'unitArea',
    labelKey: LangKeys.size,
    width: 90,
    value: _unitArea,
  ),
  ColumnDef(
    field: 'numberOfRooms',
    labelKey: LangKeys.numberOfRooms,
    width: 90,
    value: _rooms,
  ),
  ColumnDef(
    field: 'numberOfBathrooms',
    labelKey: LangKeys.bathrooms,
    width: 90,
    value: _bathrooms,
  ),
  ColumnDef(
    field: 'finishingType',
    labelKey: LangKeys.finishing,
    kind: CellKind.finishing,
    value: _finishing,
  ),
  ColumnDef(
    field: 'floor',
    labelKey: LangKeys.floor,
    kind: CellKind.floor,
    // الشرط والقيمة من نفس المسار: العمود بيظهر لو `floor` أو
    // `floorNumber` موجود، والخلية بتعرض الاتنين.
    dataFields: ['floor', 'floorNumber'],
    value: _floor,
  ),
  ColumnDef(
    field: 'deliveryStatus',
    labelKey: LangKeys.deliveryStatus,
    value: _deliveryStatus,
  ),
  ColumnDef(field: 'view', labelKey: LangKeys.theView, value: _view),
  ColumnDef(
    field: 'compoundType',
    labelKey: LangKeys.compoundKind,
    value: _compoundType,
  ),
  ColumnDef(field: 'city', labelKey: LangKeys.city, width: 100, value: _city),
  ColumnDef(field: 'area', labelKey: LangKeys.area, width: 100, value: _area),
  ColumnDef(
    field: 'subArea',
    labelKey: LangKeys.subArea,
    width: 100,
    value: _subArea,
  ),
  ColumnDef(
    field: 'totalPriceInCash',
    labelKey: LangKeys.price,
    kind: CellKind.price,
    width: 170,
    // العمود بيظهر لو أي من السعرين موجود — بـ`!= null` مش truthy،
    // وإلا السعر `0` كان بيختفي.
    dataFields: ['totalPriceInCash', 'totalPriceInInstallment'],
    value: _totalPrice,
  ),
  ColumnDef(
    field: 'pricePerMeterInCash',
    labelKey: LangKeys.pricePerMeterCash,
    kind: CellKind.price,
    width: 170,
    dataFields: ['pricePerMeterInCash', 'pricePerMeterInInstallment'],
    value: _pricePerMeter,
  ),
  ColumnDef(
    field: 'paymentSystem',
    labelKey: LangKeys.paymentSystem,
    value: _paymentSystem,
  ),
  ColumnDef(
    field: 'diagram',
    labelKey: LangKeys.diagram,
    kind: CellKind.diagram,
    sortable: false,
    width: 100,
    dataFields: ['diagram', 'locationInMasterPlan'],
    value: _diagram,
  ),
];

/// أعمدة شاشة «الردود المعلقة»: بتعرض كل البيانات بمنطق **الملكية**
/// ([UnitDisplay])، فالعمود موجود والمحتوى بيتغير حسب الدور.
const List<ColumnDef> pendingRepliesColumns = [
  // ثابتة بلا شرط: دايمًا فيه طرف مقابل وحالة للوحدة.
  ColumnDef(
    field: 'contactName',
    labelKey: LangKeys.contactName,
    alwaysVisible: true,
    width: 140,
    value: _contactName,
  ),
  ColumnDef(
    field: 'contactPhone',
    labelKey: LangKeys.contactPhone,
    alwaysVisible: true,
    width: 130,
    value: _contactPhone,
  ),
  ColumnDef(
    field: 'status',
    labelKey: LangKeys.status,
    kind: CellKind.status,
    alwaysVisible: true,
    width: 110,
    value: _status,
  ),
  ..._descriptiveColumns,
  // البيانات اللي بتحدد الوحدة بدقة — محجوبة عن غير المالك.
  ColumnDef(
    field: 'detailedAddress',
    labelKey: LangKeys.detailedAddress,
    width: 180,
    value: _detailedAddress,
  ),
  ColumnDef(
    field: 'buildingNumber',
    labelKey: LangKeys.buildingNumber,
    width: 110,
    value: _buildingNumber,
  ),
  ColumnDef(
    field: 'unitNumber',
    labelKey: LangKeys.unitNumber,
    width: 110,
    value: _unitNumber,
  ),
  ColumnDef(
    field: 'phaseNo',
    labelKey: LangKeys.phaseNo,
    width: 110,
    value: _phaseNo,
  ),
  ColumnDef(
    field: 'projectName',
    labelKey: LangKeys.projectName,
    width: 140,
    value: _projectName,
  ),
  ColumnDef(
    field: 'developerName',
    labelKey: LangKeys.developerName,
    width: 140,
    value: _developerName,
  ),
];

/// أعمدة شاشة «ردود الطلب»: الحجب هنا **بالصلاحية** لا بالملكية — قرار
/// واحد لكل الجدول.
///
/// مفيش عمود خالص لاسم المالك ورقمه، ولا لرقم المبنى والوحدة، ولا
/// للعنوان التفصيلي. ورقم الوسيط مش بيظهر كنص — بس جوه أزرار التواصل.
const List<ColumnDef> requestRepliesColumns = [
  ColumnDef(
    field: 'brokerName',
    labelKey: LangKeys.brokerName,
    alwaysVisible: true,
    width: 140,
    // من المجموعة لا من الوحدة.
    value: _groupBrokerName,
  ),
  ColumnDef(
    field: 'status',
    labelKey: LangKeys.status,
    kind: CellKind.status,
    alwaysVisible: true,
    width: 110,
    value: _status,
  ),
  ..._descriptiveColumns,
  ColumnDef(
    field: 'projectName',
    labelKey: LangKeys.projectName,
    width: 140,
    allowedFor: Roles.developerOrAdmin,
    value: _rawProjectName,
  ),
  ColumnDef(
    field: 'developerName',
    labelKey: LangKeys.developerName,
    width: 140,
    allowedFor: Roles.developerOrAdmin,
    value: _rawDeveloperName,
  ),
];

// الدوال دي top-level عشان الليستات فوق تفضل `const`.
// كل القيم الوصفية بتتقرا بـresolveField: الجذر الأول وبعده
// additionalDetails — نفس مسار فحص hasData، فالعمود ما بيظهرش بقيمة `-`.
String _contactName(Unit u, UnitDisplay d, ReplyGroup g) => d.contactName;
String _contactPhone(Unit u, UnitDisplay d, ReplyGroup g) => d.contactPhone;
String _status(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('status'));
String _modelCode(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('modelCode') ?? u.id);
String _unitOperation(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('unitOperation'));
String _type(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('type'));
String _subType(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('subUnitType'));
String _unitArea(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('unitArea'));
String _rooms(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('numberOfRooms'));
String _bathrooms(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('numberOfBathrooms'));
String _finishing(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('finishingType'));
String _floor(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('floor') ?? u.resolveField('floorNumber'));
String _deliveryStatus(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('deliveryStatus'));
String _view(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('view'));
String _compoundType(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('compoundType'));
String _city(Unit u, UnitDisplay d, ReplyGroup g) => d.cityName;
String _area(Unit u, UnitDisplay d, ReplyGroup g) => d.areaName;
String _subArea(Unit u, UnitDisplay d, ReplyGroup g) => d.subAreaName;
String _totalPrice(Unit u, UnitDisplay d, ReplyGroup g) => _text(
  u.resolveField('totalPriceInCash') ??
      u.resolveField('totalPriceInInstallment'),
);
String _pricePerMeter(Unit u, UnitDisplay d, ReplyGroup g) => _text(
  u.resolveField('pricePerMeterInCash') ??
      u.resolveField('pricePerMeterInInstallment'),
);
String _paymentSystem(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('paymentSystem'));
String _diagram(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(u.resolveField('diagram') ?? u.resolveField('locationInMasterPlan'));
String _detailedAddress(Unit u, UnitDisplay d, ReplyGroup g) =>
    d.detailedAddress;
String _buildingNumber(Unit u, UnitDisplay d, ReplyGroup g) => d.buildingNumber;
String _unitNumber(Unit u, UnitDisplay d, ReplyGroup g) => d.unitNumber;
String _phaseNo(Unit u, UnitDisplay d, ReplyGroup g) => d.phaseNo;
String _projectName(Unit u, UnitDisplay d, ReplyGroup g) => d.projectName;
String _developerName(Unit u, UnitDisplay d, ReplyGroup g) => d.developerName;
String _rawProjectName(Unit u, UnitDisplay d, ReplyGroup g) => d.rawProjectName;
String _rawDeveloperName(Unit u, UnitDisplay d, ReplyGroup g) =>
    d.rawDeveloperName;
String _groupBrokerName(Unit u, UnitDisplay d, ReplyGroup g) =>
    _text(g.brokerName);
