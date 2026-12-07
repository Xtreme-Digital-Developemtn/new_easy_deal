/// قراءة آمنة من الـjson الجاي من الـAPI.
///
/// الـAPI مش متسق: نفس الحقل بييجي `camelCase` في ريسبونس و`snake_case` في
/// غيره، والأرقام بتيجي مرة `int` ومرة `String`. الدوال دي المكان الوحيد
/// اللي بيتعامل مع ده، فباقي الكود بيشتغل على أنواع متأكد منها.
class JsonRead {
  const JsonRead._();

  /// `projectName` -> `project_name`
  static String snake(String key) => key
      .replaceAllMapped(RegExp(r'[A-Z]'), (m) => '_${m[0]!.toLowerCase()}')
      .replaceAll(RegExp(r'^_'), '');

  /// بيدوّر على المفتاح بصيغته الأصلية وبصيغة snake_case.
  ///
  /// بيرجّع `null` بس لو الحقل مش موجود فعلًا — القيمة `0` أو `false` أو
  /// النص الفاضي بترجع زي ما هي، لأنها بيانات صحيحة وإخفاؤها باج.
  static Object? value(Map<String, dynamic>? json, String key) {
    if (json == null) return null;
    if (json.containsKey(key) && json[key] != null) return json[key];
    final alt = snake(key);
    if (alt != key && json.containsKey(alt) && json[alt] != null) {
      return json[alt];
    }
    return null;
  }

  static String? text(Map<String, dynamic>? json, String key) {
    final raw = value(json, key);
    if (raw == null) return null;
    final text = raw.toString().trim();
    return text.isEmpty ? null : text;
  }

  static int? integer(Map<String, dynamic>? json, String key) {
    final raw = value(json, key);
    if (raw == null) return null;
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse(raw.toString());
  }

  static num? number(Map<String, dynamic>? json, String key) {
    final raw = value(json, key);
    if (raw == null) return null;
    if (raw is num) return raw;
    return num.tryParse(raw.toString());
  }

  static bool? boolean(Map<String, dynamic>? json, String key) {
    final raw = value(json, key);
    if (raw == null) return null;
    if (raw is bool) return raw;
    if (raw is num) return raw != 0;
    final text = raw.toString().toLowerCase().trim();
    if (text == 'true' || text == '1') return true;
    if (text == 'false' || text == '0') return false;
    return null;
  }

  static Map<String, dynamic>? map(Map<String, dynamic>? json, String key) {
    final raw = value(json, key);
    return raw is Map ? Map<String, dynamic>.from(raw) : null;
  }

  static List<Map<String, dynamic>> maps(
    Map<String, dynamic>? json,
    String key,
  ) {
    final raw = value(json, key);
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static List<String> strings(Map<String, dynamic>? json, String key) {
    final raw = value(json, key);
    if (raw is! List) return const [];
    return raw
        .where((e) => e != null)
        .map((e) => e.toString())
        .where((e) => e.trim().isNotEmpty)
        .toList();
  }

  /// الاسم باللغة المطلوبة من `{name_ar, name_en}`، والتانية fallback.
  static String? localizedName(Map<String, dynamic>? json, bool isArabic) {
    if (json == null) return null;
    final ar = text(json, 'nameAr') ?? text(json, 'name_ar');
    final en = text(json, 'nameEn') ?? text(json, 'name_en');
    final plain = text(json, 'name') ?? text(json, 'title');
    return isArabic ? (ar ?? plain ?? en) : (en ?? plain ?? ar);
  }
}
