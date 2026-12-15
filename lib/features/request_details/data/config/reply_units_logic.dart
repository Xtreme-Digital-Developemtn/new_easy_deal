/// قواعد جداول الردود والردود المعلقة والتوصيات — نفس request-replies و
/// request-pending-replies و request-recommendations في الويب (فرع
/// Nourhan_phase2). كلها دوال على الـjson الخام للوحدة عشان تتختبر من غير UI.
library;

/// فلتر "المصدر": وحدات المطورين أو وحدات الوسيط نفسه (الافتراضي own)
enum UnitSourceFilter { developers, own }

/// فلتر "الكمبوند" (الافتراضي all)
enum CompoundFilter { all, insideCompound, outsideCompound }

extension UnitSourceFilterApi on UnitSourceFilter {
  /// قيمة `source` اللي بتتبعت لـ recommend/units
  String get apiValue =>
      this == UnitSourceFilter.developers ? 'developers' : 'own';
}

extension CompoundFilterApi on CompoundFilter {
  /// قيمة `compoundScope` اللي بتتبعت لـ recommend/units، ونفس قيمة
  /// `compoundType` في الوحدة
  String get apiValue {
    switch (this) {
      case CompoundFilter.all:
        return 'all';
      case CompoundFilter.insideCompound:
        return 'inside_compound';
      case CompoundFilter.outsideCompound:
        return 'outside_compound';
    }
  }
}

/// اسم وتليفون المرسل في أول عمودين في "الردود المعلقة"
class PendingSender {
  const PendingSender({this.name, this.phone});
  final String? name;
  final String? phone;
}

class ReplyUnitsLogic {
  const ReplyUnitsLogic._();

  static bool _truthy(dynamic v) {
    if (v == null || v == false) return false;
    if (v is String) return v.isNotEmpty;
    if (v is num) return v != 0;
    return true;
  }

  static int? _id(dynamic v) =>
      v is int ? v : int.tryParse(v?.toString() ?? '');

  /// الوحدة من المطورين لو فيها modelCode أو developerName، وإلا من وحدات الوسيط
  static UnitSourceFilter unitSource(Map<String, dynamic> unit) {
    final fromDeveloper =
        _truthy(unit['modelCode']) ||
        _truthy(unit['model_code']) ||
        _truthy(unit['developerName']);
    return fromDeveloper ? UnitSourceFilter.developers : UnitSourceFilter.own;
  }

  static String unitCompound(Map<String, dynamic> unit) =>
      (unit['compoundType'] ?? unit['compound_type'] ?? '')
          .toString()
          .toLowerCase();

  static bool matchesFilters(
    Map<String, dynamic> unit,
    UnitSourceFilter source,
    CompoundFilter compound,
  ) {
    if (unitSource(unit) != source) return false;
    return compound == CompoundFilter.all ||
        unitCompound(unit) == compound.apiValue;
  }

  /// قيمة الحقل: من الوحدة الأول، ولو فاضية من additionalDetails.
  /// managementTeam بيتدوّر عليها كمان في project.
  static dynamic fieldValue(Map<String, dynamic> unit, String field) {
    var value = unit[field];
    if ((value == null || value == '') && unit['additionalDetails'] is Map) {
      value = (unit['additionalDetails'] as Map)[field];
    }
    if (field == 'managementTeam' && value == null && unit['project'] is Map) {
      value = (unit['project'] as Map)[field];
    }
    return value;
  }

  /// القيمة الفاضية: null أو "" أو قائمة فاضية. في التوصيات الصفر فاضي كمان
  /// ([zeroIsEmpty]) زي الويب.
  static bool hasValue(dynamic value, {bool zeroIsEmpty = false}) {
    if (value == null || value == '') return false;
    if (value is List && value.isEmpty) return false;
    if (zeroIsEmpty && value is num && value == 0) return false;
    return true;
  }

  /// hasDataInColumn: العمود بيظهر لو وحدة واحدة على الأقل من كل الوحدات
  /// ليها قيمة فيه. الأعمدة بتتحدد على مستوى الجدول كله مش لكل صف.
  static bool hasDataInColumn(
    Iterable<Map<String, dynamic>> units,
    String field, {
    bool zeroIsEmpty = false,
  }) => units.any(
    (u) => hasValue(fieldValue(u, field), zeroIsEmpty: zeroIsEmpty),
  );

  /// `_isSender`: الوحدة فيها replyLog، فيه سجل sender_id == user.id، ومفيش
  /// سجل receiver_id == user.id لنفس الطلب.
  static bool isSender(
    Map<String, dynamic> unit, {
    required int? userId,
    required int? requestId,
  }) {
    final logs = unit['replyLog'];
    if (logs is! List || logs.isEmpty || userId == null) return false;
    final entries = logs.whereType<Map>();
    final receivedHere = entries.any(
      (log) =>
          _id(log['receiver_id']) == userId &&
          _id(log['request_id']) == requestId,
    );
    if (receivedHere) return false;
    return entries.any((log) => _id(log['sender_id']) == userId);
  }

  static int? _brokerId(Map<String, dynamic> unit) {
    final broker = unit['broker'];
    return broker is Map ? _id(broker['id']) : null;
  }

  /// الوحدة بتاعة الوسيط الحالي (broker.id بيتخزن فيه user id)
  static bool isOwnUnit(Map<String, dynamic> unit, int? userId) =>
      userId != null && _brokerId(unit) == userId;

  /// وحدة مطور الوسيط الحالي هو اللي بعتها
  static bool isDeveloperUnitSentByMe(
    Map<String, dynamic> unit, {
    required int? userId,
    required int? requestId,
  }) =>
      _brokerId(unit) == null &&
      _truthy(unit['modelCode']) &&
      isSender(unit, userId: userId, requestId: requestId);

  /// اسم وتليفون المرسل في "الردود المعلقة"، بالترتيب:
  /// 1. الوحدة بتاعة الوسيط الحالي: ownerName و ownerPhone.
  /// 2. وحدة مطور الوسيط الحالي هو اللي بعتها: اسم وتليفون المستخدم الحالي.
  /// 3. غير كده: broker.name و broker.phone.
  /// (فرعين _replyLogEntry متعلّقين في الويب فمش متطبقين)
  static PendingSender pendingSender(
    Map<String, dynamic> unit, {
    required int? userId,
    required int? requestId,
    String? currentUserName,
    String? currentUserPhone,
  }) {
    if (isOwnUnit(unit, userId)) {
      return PendingSender(
        name: unit['ownerName']?.toString(),
        phone: unit['ownerPhone']?.toString(),
      );
    }
    if (isDeveloperUnitSentByMe(unit, userId: userId, requestId: requestId)) {
      return PendingSender(name: currentUserName, phone: currentUserPhone);
    }
    final broker = unit['broker'];
    return PendingSender(
      name: broker is Map ? broker['name']?.toString() : null,
      phone: broker is Map ? broker['phone']?.toString() : null,
    );
  }

  /// في "الردود المعلقة" خانات العنوان التفصيلي ورقم العقار والوحدة والمشروع
  /// والمطور بتتعرض بس للوحدة بتاعة الوسيط أو وحدة المطور اللي هو بعتها،
  /// وغير كده بتظهر "-".
  static bool canSeePendingPrivateCells(
    Map<String, dynamic> unit, {
    required int? userId,
    required int? requestId,
  }) =>
      isOwnUnit(unit, userId) ||
      isDeveloperUnitSentByMe(unit, userId: userId, requestId: requestId);

  /// خانة واحدة في المعلقة: الخانات العادية ظاهرة دايماً. الخاصة ظاهرة
  /// لوحدتي، ولوحدة مطور بعتها ما عدا phaseNo (زي قالب الويب).
  static bool canSeePendingCell(
    Map<String, dynamic> unit,
    String key, {
    required int? userId,
    required int? requestId,
  }) {
    if (!pendingPrivateFields.contains(key)) return true;
    if (isOwnUnit(unit, userId)) return true;
    if (key == 'phaseNo') return false;
    return isDeveloperUnitSentByMe(unit, userId: userId, requestId: requestId);
  }

  /// الخانات اللي بيطبق عليها [canSeePendingPrivateCells]
  static const pendingPrivateFields = {
    'detailedAddress',
    'buildingNumber',
    'unitNumber',
    'projectName',
    'phaseNo',
    'developerName',
  };
}
