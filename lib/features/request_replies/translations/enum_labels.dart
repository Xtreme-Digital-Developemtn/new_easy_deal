import 'package:easy_deal/features/add_property/data/config/ap_options.dart';

/// ترجمة قيم الـenum الجاية من الـAPI لنص معروض.
///
/// معظم القيم معرّفة أصلًا في [ApOptions] (نفس قوائم شاشة إضافة الوحدة)،
/// والقيم اللي مش موجودة هناك (حالة الوحدة، `village`) متعرّفة هنا.
///
/// ⚠️ القيمة غير المعروفة بترجع **زي ما هي** مش فراغ: المستخدم يشوف
/// `some_new_status` أحسن من خانة فاضية، وإحنا نلاقي الحقل الناقص.
class EnumLabels {
  const EnumLabels._();

  static const Map<String, _Label> _extra = {
    // حالة الوحدة
    'sold': _Label('مباع', 'Sold'),
    'available': _Label('متاح', 'Available'),
    'new': _Label('جديد', 'New'),
    'reserved': _Label('محجوز', 'Reserved'),
    // نطاق الكمبوند - `village` كانت ناقصة من الفلاتر الأصلية
    'inside_compound': _Label('داخل كمبوند', 'Inside Compound'),
    'outside_compound': _Label('خارج كمبوند', 'Outside Compound'),
    'village': _Label('قرية سياحية', 'Village'),
  };

  /// النص المعروض لقيمة enum، أو القيمة نفسها لو مش معروفة.
  static String label(String? value, bool isArabic) {
    final raw = value?.trim();
    if (raw == null || raw.isEmpty) return '';

    final extra = _extra[_canonical(raw)];
    if (extra != null) return isArabic ? extra.ar : extra.en;

    final fromOptions = ApOptions.label(raw, isArabic);
    return fromOptions.isEmpty ? raw : fromOptions;
  }

  static String _canonical(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_');
}

class _Label {
  const _Label(this.ar, this.en);
  final String ar;
  final String en;
}
