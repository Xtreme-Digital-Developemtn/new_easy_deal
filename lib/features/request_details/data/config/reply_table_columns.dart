import '../../../../lang/lang_keys.dart';
import 'recommended_fields.dart';

/// الجدول اللي الأعمدة بتتحسب له
enum ReplyTableKind { replies, pendingReplies, recommendations }

/// أعمدة جداول الردود والردود المعلقة والتوصيات بنفس ترتيب الويب. كل عمود
/// بيظهر بس لو hasDataInColumn رجّعت true (ReplyUnitsLogic).
class ReplyTableColumns {
  const ReplyTableColumns._();

  /// كل الحقول المعروفة بالمفتاح، من RecommendedFields + الحقول اللي مش فيها
  static final Map<String, RecommendedField> _byKey = {
    for (final f in RecommendedFields.highlights) f.key: f,
    for (final g in RecommendedFields.groups)
      for (final f in g.fields) f.key: f,
    for (final f in RecommendedFields.contacts) f.key: f,
    // عناوين جدول التوصيات زي الويب: "اسم العميل" و"رقم التليفون"
    'ownerName': const RecommendedField('ownerName', LangKeys.clientName),
    'ownerPhone': const RecommendedField(
      'ownerPhone',
      LangKeys.telephoneNumber,
      RecommendedFieldKind.phone,
    ),
    'phaseNo': const RecommendedField('phaseNo', LangKeys.phaseName),
    'diagram': const RecommendedField(
      'diagram',
      LangKeys.unitDiagram,
      RecommendedFieldKind.image,
    ),
    'locationInMasterPlan': const RecommendedField(
      'locationInMasterPlan',
      LangKeys.masterPlanLocation,
      RecommendedFieldKind.image,
    ),
  };

  static RecommendedField? field(String key) => _byKey[key];

  /// عناوين أعمدة بتختلف في الجداول عن اسم الحقل العادي (مفتاح الحقل => مفتاح
  /// الترجمة)
  static const _headerLabels = {
    'floorNumber': LangKeys.storeyNumber,
    'legalStatus': LangKeys.legalCondition,
    'financialStatus': LangKeys.financialStatement,
  };

  /// مفتاح ترجمة عنوان العمود، ولو الحقل مش معروف المفتاح نفسه
  static String headerLabelKey(String key) =>
      _headerLabels[key] ?? field(key)?.labelKey ?? key;

  // ترتيب الأعمدة من request-replies.component.html. رقم العقار ورقم الوحدة
  // متعلّقين في الويب فمخفيين دايماً.
  static const _replies = [
    'unitOperation',
    'type',
    'subUnitType',
    'city',
    'area',
    'subArea',
    'otherSubAreas',
    'compoundType',
    'projectName',
    'phaseNo',
    'developerName',
    'floor',
    'unitArea',
    'numberOfRooms',
    'numberOfBathrooms',
    'view',
    'deliveryDate',
    'finishingType',
    'diagram',
    'locationInMasterPlan',
    'pricePerMeterInCash',
    'pricePerMeterInInstallment',
    'totalPriceInCash',
    'totalPriceInInstallment',
    'mallName',
    'floorNumber',
    'numberOfFloors',
    'unitAreaMin',
    'unitAreaMax',
    'groundArea',
    'buildingArea',
    'gardenArea',
    'terraceArea',
    'unitFacing',
    'unitLayoutStatus',
    'buildingLayoutStatus',
    'unitDesign',
    'unitDescription',
    'deliveryStatus',
    'fitOutCondition',
    'legalStatus',
    'furnishingStatus',
    'buildingLicense',
    'buildingDeadline',
    'activity',
    'shopActivity',
    'financialStatus',
    'parkingStatus',
    'clubStatus',
    'groundLayoutStatus',
    'rentRecurrence',
    'requiredInsurance',
    'villageName',
    'compoundName',
    'caption',
    'otherExpenses',
    'insuranceValue',
    'projectConstructor',
    'projectManagement',
    'paymentSystem',
    'unitPrice',
    'unitPriceSuggestions',
    'dailyRent',
    'monthlyRent',
    'askingPrice',
    'requestedOver',
    'notes',
    'otherAccessories',
    'status',
  ];

  // request-pending-replies.component.html (أول عمودين اسم وتليفون المرسل
  // بيتحسبوا لوحدهم)
  static const _pending = [
    'unitOperation',
    'type',
    'subUnitType',
    'city',
    'area',
    'subArea',
    'otherSubAreas',
    'detailedAddress',
    'compoundType',
    'buildingNumber',
    'projectName',
    'phaseNo',
    'developerName',
    'unitNumber',
    'floor',
    'unitArea',
    'numberOfRooms',
    'numberOfBathrooms',
    'view',
    'deliveryDate',
    'finishingType',
    'diagram',
    'locationInMasterPlan',
    'pricePerMeterInCash',
    'pricePerMeterInInstallment',
    'totalPriceInCash',
    'totalPriceInInstallment',
    'mallName',
    'floorNumber',
    'numberOfFloors',
    'unitAreaMin',
    'unitAreaMax',
    'groundArea',
    'buildingArea',
    'gardenArea',
    'terraceArea',
    'unitFacing',
    'unitLayoutStatus',
    'buildingLayoutStatus',
    'unitDesign',
    'unitDescription',
    'deliveryStatus',
    'fitOutCondition',
    'legalStatus',
    'furnishingStatus',
    'buildingLicense',
    'buildingDeadline',
    'activity',
    'shopActivity',
    'financialStatus',
    'parkingStatus',
    'clubStatus',
    'groundLayoutStatus',
    'rentRecurrence',
    'requiredInsurance',
    'villageName',
    'compoundName',
    'caption',
    'otherExpenses',
    'insuranceValue',
    'projectConstructor',
    'projectManagement',
    'managementTeam',
    'paymentSystem',
    'unitPrice',
    'unitPriceSuggestions',
    'dailyRent',
    'monthlyRent',
    'askingPrice',
    'requestedOver',
    'notes',
    'otherAccessories',
    'status',
  ];

  // request-recommendations.component.html
  static const _recommendations = [
    'ownerName', 'ownerPhone', 'unitOperation', 'type', 'subUnitType',
    'compoundType', 'projectName', 'phaseNo', 'developerName',
    'managementTeam', 'unitNumber', 'floor', 'buildingNumber', 'unitArea',
    'numberOfRooms', 'numberOfBathrooms', 'city', 'area', 'subArea',
    'otherSubAreas', 'detailedAddress', 'view', 'deliveryDate',
    'finishingType', 'diagram', 'locationInMasterPlan', 'pricePerMeterInCash',
    'pricePerMeterInInstallment', 'totalPriceInCash',
    'totalPriceInInstallment', 'mallName', 'floorNumber', 'numberOfFloors',
    'unitAreaMin', 'unitAreaMax', 'groundArea', 'buildingArea', 'gardenArea',
    'terraceArea', 'unitFacing', 'unitLayoutStatus', 'buildingLayoutStatus',
    'unitDesign', 'unitDescription', 'deliveryStatus', 'fitOutCondition',
    'legalStatus', 'furnishingStatus', 'buildingLicense', 'buildingDeadline',
    'activity', 'shopActivity', 'financialStatus', 'parkingStatus',
    'clubStatus', 'projectConstructor', 'projectManagement', 'paymentMethod',
    'unitPrice', 'unitPriceSuggestions', 'dailyRent', 'monthlyRent',
    'askingPrice', 'requestedOver', 'notes', 'paymentSystem',
    'insuranceValue', 'rentRecurrence', 'requiredInsurance', 'villageName',
    // اسم الكمبوند اتشال من جدول التوصيات
    'caption', 'otherExpenses', 'groundLayoutStatus',
    'otherAccessories', 'status',
  ];

  /// أعمدة المشروع والمرحلة والمطور: في "الردود" بتظهر بس لو المستخدم مش
  /// broker ولا client. في المعلقة والتوصيات من غير شرط دور.
  static const roleRestrictedInReplies = {
    'projectName',
    'phaseNo',
    'developerName',
  };

  /// أعمدة أسعار في التوصيات بتظهر دايماً، ولو السعر فاضي أو null أو 0
  /// بيتعرض "0 جنيه مصري" بدل خانة فاضية.
  static const zeroDefaultPriceKeys = {
    'pricePerMeterInInstallment',
    'totalPriceInCash',
    'totalPriceInInstallment',
  };

  static List<String> keysFor(ReplyTableKind kind, {required String userRole}) {
    switch (kind) {
      case ReplyTableKind.replies:
        final hideProject = userRole == 'broker' || userRole == 'client';
        return [
          for (final k in _replies)
            if (!(hideProject && roleRestrictedInReplies.contains(k))) k,
        ];
      case ReplyTableKind.pendingReplies:
        return _pending;
      case ReplyTableKind.recommendations:
        return _recommendations;
    }
  }
}
