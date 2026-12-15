import '../../../../main_imports.dart';

/// اختيار الاسم المعروض من بدائل الـAPI (عربي / إنجليزي / اسم من غير لغة).
class LocalizedName {
  const LocalizedName._();

  /// لغة التطبيق الأول، وبعدها الاسم اللي من غير لغة، وبعدها اللغة التانية
  static String? pick(
    BuildContext context, {
    String? ar,
    String? en,
    String? plain,
  }) => context.isArabic ? (ar ?? plain ?? en) : (en ?? plain ?? ar);

  /// فاصل عربي للغة العربية وفاصل لاتيني للإنجليزية
  static String separator(BuildContext context) =>
      context.isArabic ? '، ' : ', ';

  /// نص نضيف، أو `null` لو القيمة فاضية أو "null"
  static String? text(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty || text == 'null' ? null : text;
  }
}
