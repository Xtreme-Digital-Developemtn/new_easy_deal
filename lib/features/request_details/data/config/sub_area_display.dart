import '../../../../main_imports.dart';
import '../models/request_details_model.dart';
import 'localized_name.dart';

/// المناطق الفرعية جايه جوه كل عنصر في `locations[].areas` بالشكل:
/// `{"area": {...}, "sub_areas": [{"name_ar": "...", "name_en": "...",
///   "other_sub_areas": [{"name": "..."}]}]}`
///
/// [fromLocations] بيرجّع اسم المنطقة الفرعية زي ما هو (حتى لو "أخرى")،
/// و[otherNamesFromLocations] بيرجّع الأسماء المخصصة اللي في
/// `other_sub_areas`، فبيتعرضوا في صفين: "المنطقة الفرعية: أخرى" وتحته
/// "اسم المنطقة الفرعية الأخرى: ...".
class SubAreaDisplay {
  const SubAreaDisplay._();

  /// أسماء المناطق الفرعية من كل الـlocations في الطلب، أو `null` لو مفيش
  /// (الصف بيختفي بالكامل في الحالة دي).
  static String? fromLocations(
    BuildContext context,
    List<Locations>? locations,
  ) => _join(context, [
    for (final subArea in _subAreas(locations)) ?_nameOf(context, subArea),
  ]);

  /// الأسماء المخصصة للمنطقة الفرعية "أخرى"، أو `null` لو مفيش.
  static String? otherNamesFromLocations(
    BuildContext context,
    List<Locations>? locations,
  ) => _join(context, [
    for (final subArea in _subAreas(locations)) ..._otherNamesOf(subArea),
  ]);

  static Iterable<dynamic> _subAreas(List<Locations>? locations) sync* {
    for (final location in locations ?? const <Locations>[]) {
      for (final area in location.areas ?? const []) {
        if (area is! Map) continue;
        final subAreas = area['sub_areas'] ?? area['subAreas'];
        if (subAreas is Iterable) yield* subAreas;
      }
    }
  }

  /// من غير تكرار نفس الاسم
  static String? _join(BuildContext context, List<String> names) =>
      names.isEmpty
      ? null
      : names.toSet().join(LocalizedName.separator(context));

  static String? _nameOf(BuildContext context, dynamic subArea) {
    if (subArea is String) return LocalizedName.text(subArea);
    // ids لوحدها مش اسم يتعرض للمستخدم
    if (subArea is! Map) return null;

    return LocalizedName.pick(
      context,
      ar: LocalizedName.text(subArea['name_ar'] ?? subArea['nameAr']),
      en: LocalizedName.text(subArea['name_en'] ?? subArea['nameEn']),
      plain: LocalizedName.text(subArea['name'] ?? subArea['title']),
    );
  }

  static List<String> _otherNamesOf(dynamic subArea) {
    if (subArea is! Map) return const [];
    final others = subArea['other_sub_areas'] ?? subArea['otherSubAreas'];
    if (others is! Iterable) return const [];
    return [
      for (final other in others)
        ?LocalizedName.text(
          other is Map
              ? other['name'] ?? other['name_ar'] ?? other['nameAr']
              : other,
        ),
    ];
  }
}
