import 'package:flutter/material.dart';

extension LocaleExtensions on BuildContext {
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';

  /// الاسم المناسب للغة الحالية من زوج `name_ar` / `name_en` الجاي من الـ API.
  ///
  /// الريسبونس مش دايماً فيه اللغتين: لو اللي محتاجينه ناقص بنرجع التانية
  /// بدل ما نسيب الخانة فاضية. كان كل شاشة بتعمل الاختيار بنفسها، وفي
  /// شاشات كانت بتستخدم `name_ar` أو `name_en` لوحده مهما كانت اللغة.
  String localizedName(dynamic nameAr, dynamic nameEn) {
    final ar = nameAr?.toString().trim() ?? '';
    final en = nameEn?.toString().trim() ?? '';
    if (isArabic) return ar.isNotEmpty ? ar : en;
    return en.isNotEmpty ? en : ar;
  }

  /// نفس [localizedName] بس للماب الجاية من الـ API زي ما هي (من غير موديل).
  String localizedNameFromMap(
    Map<String, dynamic>? json, {
    String arKey = 'name_ar',
    String enKey = 'name_en',
  }) =>
      localizedName(json?[arKey], json?[enKey]);
}
