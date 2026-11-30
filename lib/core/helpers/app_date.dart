import 'package:intl/intl.dart';

import '../shared_cubits/lang_cubit/lang_cubit.dart';

/// تنسيق التواريخ الجاية من الـ API بلغة التطبيق.
///
/// قبل كده كل شاشة كانت بتنسّق التاريخ بنفسها بجدول شهور ثابت: شاشة آخر
/// الطلبات بأسماء عربية ثابتة، وتفاصيل الطلب بأسماء إنجليزية ثابتة. فالتاريخ
/// كان بيفضل على لغة واحدة مهما كانت لغة التطبيق.
///
/// `ar_EG` عشان الشهور والأرقام تطلع عربية (١٢ يناير ٢٠٢٦) — `ar` لوحدها في
/// حزمة `intl` أرقامها لاتينية. لازم يكون `initializeDateFormatting()`
/// اتنادت في `main` قبل أي استخدام.
abstract class AppDate {
  static String get _locale =>
      LanguageCubit.currentCode == 'ar' ? 'ar_EG' : 'en';

  static DateTime? _parse(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    final text = raw.toString().trim();
    if (text.isEmpty) return null;
    return DateTime.tryParse(text);
  }

  /// "12 يناير 2026" / "Jan 12, 2026". بترجّع النص الأصلي لو مش تاريخ صالح.
  static String? medium(dynamic raw, {String? fallback}) {
    final date = _parse(raw);
    if (date == null) return fallback ?? raw?.toString();
    return DateFormat.yMMMd(_locale).format(date);
  }

  /// "12/1/2026" بأرقام اللغة الحالية.
  static String? short(dynamic raw, {String? fallback}) {
    final date = _parse(raw);
    if (date == null) return fallback ?? raw?.toString();
    return DateFormat.yMd(_locale).format(date);
  }

  /// التاريخ والوقت مع بعض.
  static String? dateTime(dynamic raw, {String? fallback}) {
    final date = _parse(raw);
    if (date == null) return fallback ?? raw?.toString();
    return '${DateFormat.yMMMd(_locale).format(date)} '
        '${DateFormat.jm(_locale).format(date)}';
  }
}
