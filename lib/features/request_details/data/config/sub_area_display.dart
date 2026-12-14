import 'package:easy_deal/features/request_details/data/models/request_details_model.dart';

import '../../../../main_imports.dart';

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

  /// فاصل عربي للغة العربية وفاصل لاتيني للإنجليزية
  static String _separator(BuildContext context) =>
      context.isArabic ? '، ' : ', ';

  /// أسماء المناطق الفرعية من كل الـlocations في الطلب، أو `null` لو مفيش
  /// (الصف بيختفي بالكامل في الحالة دي).
  static String? fromLocations(
    BuildContext context,
    List<Locations>? locations,
  ) =>
      _collect(context, locations, _namesOf);

  /// الأسماء المخصصة للمنطقة الفرعية "أخرى"، أو `null` لو مفيش.
  static String? otherNamesFromLocations(
    BuildContext context,
    List<Locations>? locations,
  ) =>
      _collect(context, locations, (_, subArea) => _otherNamesOf(subArea));

  static String? fromAreas(BuildContext context, List<dynamic>? areas) =>
      _collectAreas(context, areas, _namesOf);

  static String? _collect(
    BuildContext context,
    List<Locations>? locations,
    List<String> Function(BuildContext, dynamic) pick,
  ) {
    if (locations == null || locations.isEmpty) return null;
    return _collectAreas(
      context,
      locations.expand((location) => location.areas ?? const []).toList(),
      pick,
    );
  }

  static String? _collectAreas(
    BuildContext context,
    List<dynamic>? areas,
    List<String> Function(BuildContext, dynamic) pick,
  ) {
    if (areas == null || areas.isEmpty) return null;

    final names = <String>{}; // Set يمنع تكرار نفس الاسم
    for (final area in areas) {
      if (area is! Map) continue;
      final subAreas = area['sub_areas'] ?? area['subAreas'];
      if (subAreas is! Iterable) continue;
      for (final subArea in subAreas) {
        names.addAll(pick(context, subArea));
      }
    }

    if (names.isEmpty) return null;
    return names.join(_separator(context));
  }

  static List<String> _namesOf(BuildContext context, dynamic subArea) {
    if (subArea == null) return const [];

    if (subArea is String) {
      final name = _text(subArea);
      return name == null ? const [] : [name];
    }

    // ids لوحدها مش اسم يتعرض للمستخدم
    if (subArea is! Map) return const [];

    final ar = _text(subArea['name_ar'] ?? subArea['nameAr']);
    final en = _text(subArea['name_en'] ?? subArea['nameEn']);
    final plain = _text(subArea['name'] ?? subArea['title']);

    final resolved = context.isArabic ? (ar ?? plain ?? en) : (en ?? plain ?? ar);
    return resolved == null ? const [] : [resolved];
  }

  static List<String> _otherNamesOf(dynamic subArea) {
    if (subArea is! Map) return const [];
    final others = subArea['other_sub_areas'] ?? subArea['otherSubAreas'];
    if (others is! Iterable) return const [];
    final customs = <String>[];
    for (final other in others) {
      final name = other is Map
          ? _text(other['name'] ?? other['name_ar'] ?? other['nameAr'])
          : _text(other);
      if (name != null) customs.add(name);
    }
    return customs;
  }

  static String? _text(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty || text == 'null') return null;
    return text;
  }
}
