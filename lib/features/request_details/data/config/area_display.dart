import '../../../../main_imports.dart';
import '../models/request_details_model.dart';
import 'localized_name.dart';

/// `areas` جايه من الـAPI كـ `List<dynamic>` وممكن تكون:
/// - `List<String>`            => ["مدينة نصر", "المعادي"]
/// - `List<Map>`               => [{"name_ar": "...", "name_en": "..."}]
/// - `List<Map>` جواها area    => [{"area": {"name_ar": "..."}}]
/// - `List<int>` (ids بس)      => [12, 15]
///
/// الكلاس ده بيحوّلها لنص مقروء بلغة التطبيق بدل الـ`toString()` الخام.
class AreaDisplay {
  const AreaDisplay._();

  /// أسماء المناطق من كل الـlocations في الطلب (مش أولهم بس) من غير تكرار،
  /// أو `null` لو مفيش.
  static String? fromLocations(
    BuildContext context,
    List<Locations>? locations,
  ) {
    final names = <String>{
      for (final location in locations ?? const <Locations>[])
        for (final area in location.areas ?? const []) ?_nameOf(context, area),
    };
    return names.isEmpty ? null : names.join(LocalizedName.separator(context));
  }

  static String? _nameOf(BuildContext context, dynamic area) {
    // ids لوحدها مش اسم يتعرض للمستخدم
    if (area is String) return area.trim().isEmpty ? null : area.trim();
    if (area is! Map) return null;

    // بعض الـresponses بتلفّ المنطقة جوه object باسم area
    final nested = area['area'];
    if (nested is Map) {
      final nestedName = _nameOf(context, nested);
      if (nestedName != null) return nestedName;
    }

    return LocalizedName.pick(
      context,
      ar: LocalizedName.text(area['name_ar'] ?? area['nameAr']),
      en: LocalizedName.text(area['name_en'] ?? area['nameEn']),
      plain: LocalizedName.text(
        area['name'] ?? area['title'] ?? area['area_name'],
      ),
    );
  }
}
