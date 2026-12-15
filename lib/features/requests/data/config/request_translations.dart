/// ترجمة القيم الإنجليزية الثابتة الجاية من API الطلبات
/// (type / unit / status / specializationScope).
///
/// كانت عربي بس: كل الجدول ده كان `Map<String, String>` بيرجّع العربي مهما
/// كانت لغة التطبيق، فقايمة الطلبات وتفاصيل الطلب كانوا بيفضلوا عربي في
/// الواجهة الإنجليزية. النصوص العربية زي ما هي بالحرف، والإنجليزي بس اللي
/// اتضاف.
///
/// الأسماء (أشخاص، شركات، عناوين) مش داخلة هنا عن قصد وبتتعرض زي ما هي.
class RequestTranslations {
  const RequestTranslations._();

  static const Map<String, _Label> _type = {
    'Sell': _Label('بيع', 'Sell'),
    'Purchasing': _Label('شراء', 'Purchase'),
    'Rent_in': _Label('استئجار', 'Rent In'),
    'Rent_out': _Label('تأجير', 'Rent Out'),
  };

  static const Map<String, _Label> _status = {
    'new': _Label('جديد', 'New'),
    'in_processing': _Label('جاري تنفيذ طلبك', 'Your request is in progress'),
    'finished': _Label('طلب مكتمل', 'Completed'),
    'completed': _Label('طلب مكتمل', 'Completed'),
    'pending': _Label('قيد الانتظار', 'Pending'),
    'accepted': _Label('مقبول', 'Accepted'),
    'rejected': _Label('مرفوض', 'Rejected'),
    'cancelled': _Label('ملغي', 'Cancelled'),
    'canceled': _Label('ملغي', 'Cancelled'),
  };

  static const Map<String, _Label> _specializationScope = {
    'Purchase Sell Outside Compound': _Label(
      'شراء/بيع خارج الكمبوند',
      'Purchase / Sell Outside Compound',
    ),
    'Primary Inside Compound': _Label(
      'برايمرى داخل كمبوند',
      'Primary Inside Compound',
    ),
    'Resale Inside Compound': _Label(
      'ريسيل داخل كمبوند',
      'Resale Inside Compound',
    ),
    'Rentals Outside Compound': _Label(
      'ايجارات خارج كمبوند',
      'Rentals Outside Compound',
    ),
    'Rentals Inside Compound': _Label(
      'ايجارات داخل كمبوند',
      'Rentals Inside Compound',
    ),
  };

  static const Map<String, _Label> _unit = {
    'Apartments': _Label('شقة', 'Apartments'),
    'Pharmacies': _Label('صيدليات', 'Pharmacies'),
    'Duplexes': _Label('دوبلكس', 'Duplexes'),
    'Vacation_villa': _Label('فيلا مصيف', 'Vacation Villa'),
    'I_villa': _Label('اي فيلا', 'I-Villa'),
    'Warehouse_lands': _Label('أراضي مخازن', 'Warehouse Lands'),
    'Factory_lands': _Label('أراضي مصانع', 'Factory Lands'),
    'Commercial_administrative_buildings': _Label(
      'مباني تجارية إدارية',
      'Commercial & Administrative Buildings',
    ),
    'Commercial_stores': _Label('محلات تجارية', 'Commercial Stores'),
    'Medical_clinics': _Label('عيادات طبية', 'Medical Clinics'),
    'Administrative_units': _Label('وحدات إدارية', 'Administrative Units'),
    'Villas': _Label('فيلات', 'Villas'),
    'Town_houses': _Label('تاون هاوس', 'Town Houses'),
    'Twin_houses': _Label('توين هاوس', 'Twin Houses'),
    'Standalone_villas': _Label('فيلات مستقلة', 'Standalone Villas'),
    'Residential_buildings': _Label('مباني سكنية', 'Residential Buildings'),
    'Chalets': _Label('شاليهات', 'Chalets'),
    'Hotels': _Label('فنادق', 'Hotels'),
    'Basements': _Label('بيزمنت', 'Basements'),
    'Roofs': _Label('أدوار روف', 'Roofs'),
    'Studios': _Label('استوديو', 'Studios'),
    'Penthouses': _Label('بنت هاوس', 'Penthouses'),
    'Residential_lands': _Label('أراضي سكنية', 'Residential Lands'),
    'Commercial_administrative_lands': _Label(
      'أراضي تجارية إدارية',
      'Commercial & Administrative Lands',
    ),
  };

  static String type(dynamic raw, bool isArabic) =>
      _lookup(_type, raw, isArabic);

  static String status(dynamic raw, bool isArabic) =>
      _lookup(_status, raw, isArabic);

  static String specializationScope(dynamic raw, bool isArabic) =>
      _lookup(_specializationScope, raw, isArabic);

  static String unit(dynamic raw, bool isArabic) =>
      _lookup(_unit, raw, isArabic);

  /// عنوان العرض ("بيع شقة" / "Sell Apartments") مبني من النوع + الوحدة بدل
  /// العنوان المجمّع الجاهز الجاي من الـ API.
  static String title(dynamic rawType, dynamic rawUnit, bool isArabic) =>
      '${type(rawType, isArabic)} ${unit(rawUnit, isArabic)}'.trim();

  /// القيمة غير المعروفة بترجع زي ما هي: أفضل من خانة فاضية، وبتبان في
  /// التست إن فيه قيمة جديدة من السيرفر محتاجة تتضاف هنا.
  static String _lookup(Map<String, _Label> map, dynamic raw, bool isArabic) {
    if (raw == null) return '';
    final key = raw.toString();
    final hit = map[key] ?? _normalized(map)[_normalize(key)];
    return hit == null ? key : hit.of(isArabic);
  }

  /// نسخة من الجدول مفاتيحها مُوحّدة، بتتبني مرة واحدة لكل جدول.
  static final Map<Map<String, _Label>, Map<String, _Label>> _normCache = {};

  static Map<String, _Label> _normalized(Map<String, _Label> map) =>
      _normCache.putIfAbsent(
        map,
        () => {
          for (final entry in map.entries) _normalize(entry.key): entry.value,
        },
      );

  /// نفس القيمة بتوصل بأكتر من شكل: القايمة بتجيب `Sell` و
  /// `Purchase Sell Outside Compound` من الـ API، والفلتر بيبعت
  /// `sell` و`purchase_sell_outside_compound`. قبل كده كان لكل واحد جدول
  /// ترجمة لوحده وكانوا اختلفوا فعلاً في صياغة بعض القيم.
  static String _normalize(String raw) =>
      raw.trim().toLowerCase().replaceAll(RegExp(r'[\s/-]+'), '_');
}

class _Label {
  const _Label(this.ar, this.en);

  final String ar;
  final String en;

  String of(bool isArabic) => isArabic ? ar : en;
}
