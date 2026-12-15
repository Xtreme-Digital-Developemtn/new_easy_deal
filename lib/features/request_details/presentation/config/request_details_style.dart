import '../../../../main_imports.dart';

/// ألوان شاشة تفاصيل الطلب المشتركة بين أكتر من ويدجت
class RequestDetailsColors {
  const RequestDetailsColors._();

  /// الكحلي: العناوين والقيم والأزرار
  static const Color navy = Color(0xff202477);

  /// بوردر الكروت والفاصل بين الصفوف
  static const Color border = Color(0xffD8E1FF);

  static const Color divider = Color(0xffEEEEEE);

  /// عنوان الحقل جنب قيمته
  static const Color label = Color(0xff888888);

  /// النصوص الثانوية والحالات اللي ملهاش لون
  static const Color muted = Color(0xff666666);

  static const Color bodyText = Color(0xff333333);
}

class RequestDetailsStyles {
  const RequestDetailsStyles._();

  /// عنوان الحقل (يمين الصف)
  static const TextStyle rowLabel = TextStyle(
    fontSize: 13,
    color: RequestDetailsColors.label,
  );

  /// قيمة الحقل (شمال الصف)
  static const TextStyle rowValue = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: RequestDetailsColors.navy,
  );
}
