import '../models/current_user.dart';
import '../models/json_read.dart';
import '../models/unit.dart';
import 'unit_role.dart';
// بـprefix عشان اسم الدالة هو نفس اسم الحقل في الكلاس، وجوه الـfactory
// الحقل هو اللي بيكسب.
import 'unit_role.dart' as role_logic show isDeveloperUnit;

/// النص اللي بيظهر في الخانة لما البيانات محجوبة أو ناقصة.
const String kHiddenValue = '-';

/// القيم النصية الجاهزة للعرض لوحدة واحدة، محسوبة **مرة واحدة** برّه
/// الـ`build` وبرّه أي شرط.
///
/// المبدأ: العمود موجود دايمًا والمحتوى هو اللي بيتغير. ممنوع نكتب فروع
/// شرطية كل فرع منها يرجّع عدد خلايا مختلف — ده بيزحزح الأعمدة عن عناوينها
/// (باج موجود في النسخة الأصلية).
class UnitDisplay {
  const UnitDisplay({
    required this.role,
    required this.isDeveloperUnit,
    required this.contactName,
    required this.contactPhone,
    required this.detailedAddress,
    required this.buildingNumber,
    required this.unitNumber,
    required this.phaseNo,
    required this.projectName,
    required this.developerName,
    required this.rawProjectName,
    required this.rawDeveloperName,
    required this.cityName,
    required this.areaName,
    required this.subAreaName,
  });

  final UnitRole role;
  final bool isDeveloperUnit;

  /// اسم ورقم **الطرف اللي هتعامل معاه** (قاعدة أ) — العمودين دايمًا
  /// ظاهرين والمحتوى بيتغير حسب الدور.
  final String contactName;
  final String contactPhone;

  /// (قاعدة ب) العنوان الكامل للمالك، أو لمُرسِل وحدة مطوّر.
  final String detailedAddress;

  /// (قاعدة ج) الحقول اللي مجتمعة بتحدد الوحدة بدقة وتسمح بتجاوز الوسيط.
  final String buildingNumber;
  final String unitNumber;
  final String phaseNo;
  final String projectName;
  final String developerName;

  /// اسم المشروع/المطوّر من غير حجب الملكية — للشاشات اللي بتحجبهم
  /// **بالصلاحية** (دور المستخدم) لا بالملكية. مع fallback على
  /// `additionalDetails`.
  final String rawProjectName;
  final String rawDeveloperName;

  final String cityName;
  final String areaName;
  final String subAreaName;

  /// بتبني كل القيم مرة واحدة. [isArabic] للأسماء الجاية كـ
  /// `{name_ar, name_en}` من الـAPI.
  factory UnitDisplay.from(
    Unit unit,
    CurrentUser me,
    int requestId, {
    bool isArabic = true,
  }) {
    final role = resolveUnitRole(unit, me, requestId);
    final developerUnit = role_logic.isDeveloperUnit(unit);
    final isOwner = role == UnitRole.owner;

    // مُرسِل وحدة مطوّر بيشوف بيانات الوحدة عشان يقدر يكمّل البيع،
    // ما عدا رقم المرحلة.
    final developerSender = developerUnit && role == UnitRole.sender;
    final canSeeIdentifiers = isOwner || developerSender;

    final received = receivedEntry(unit, me, requestId);

    final String contactName;
    final String contactPhone;
    switch (role) {
      case UnitRole.owner:
        contactName = _show(unit.ownerName);
        contactPhone = _show(unit.ownerPhone);
      case UnitRole.receiver:
        contactName = _show(received?.senderName);
        contactPhone = _show(received?.senderPhone);
      case UnitRole.sender:
        contactName = _show(me.name);
        contactPhone = _show(me.phone);
      case UnitRole.outsider:
        contactName = _show(unit.broker?.name);
        contactPhone = _show(unit.broker?.phone);
    }

    final resolvedProject =
        unit.projectName ?? unit.additionalDetails?.projectName;
    final resolvedDeveloper =
        unit.developerName ?? unit.additionalDetails?.developerName;

    return UnitDisplay(
      role: role,
      isDeveloperUnit: developerUnit,
      contactName: contactName,
      contactPhone: contactPhone,
      detailedAddress: canSeeIdentifiers
          ? _show(unit.detailedAddress)
          : kHiddenValue,
      buildingNumber: canSeeIdentifiers
          ? _show(unit.buildingNumber)
          : kHiddenValue,
      unitNumber: canSeeIdentifiers ? _show(unit.unitNumber) : kHiddenValue,
      // رقم المرحلة للمالك بس — مُرسِل وحدة المطوّر ماياخدهوش.
      phaseNo: isOwner ? _show(unit.phaseNo) : kHiddenValue,
      projectName: canSeeIdentifiers ? _show(resolvedProject) : kHiddenValue,
      developerName: canSeeIdentifiers
          ? _show(resolvedDeveloper)
          : kHiddenValue,
      rawProjectName: _show(resolvedProject),
      rawDeveloperName: _show(resolvedDeveloper),
      // نفس مسار hasData: الجذر الأول وبعده additionalDetails.
      cityName: _show(
        JsonRead.localizedName(
          unit.city ?? _asMap(unit.resolveField('city')),
          isArabic,
        ),
      ),
      areaName: _show(
        JsonRead.localizedName(
          unit.area ?? _asMap(unit.resolveField('area')),
          isArabic,
        ),
      ),
      subAreaName: _show(
        JsonRead.localizedName(
          unit.subArea ?? _asMap(unit.resolveField('subArea')),
          isArabic,
        ),
      ),
    );
  }

  static Map<String, dynamic>? _asMap(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : null;

  /// أي قيمة ناقصة أو فاضية بتتحوّل لـ`-` بدل ما تسيب الخانة فاضية.
  static String _show(String? value) {
    final text = value?.trim();
    return (text == null || text.isEmpty) ? kHiddenValue : text;
  }
}
