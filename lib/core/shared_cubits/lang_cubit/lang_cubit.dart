import 'package:easy_localization/easy_localization.dart';

import '../../../main_imports.dart';
import '../session/app_session.dart';

class LanguageCubit extends Cubit<Locale> {
  LanguageCubit() : super(_getSavedLocale());

  static const List<String> supportedCodes = ['ar', 'en'];
  static const String fallbackCode = 'ar';

  /// اللغة المحفوظة في الكاش هي المصدر الوحيد للحقيقة.
  ///
  /// كانت بترجّع `ar` ثابتة، وبما إن `MyApp` بتعمل `setLocale` بالقيمة
  /// اللي جاية من الكيوبت، فالإنجليزي كان بيرجع عربي مع كل فتح للتطبيق
  /// مهما كان المستخدم اختار إيه.
  static Locale _getSavedLocale() => Locale(currentCode, '');

  /// اللغة الحالية كـ code — للاستخدام بره الـ widget tree (إنترسيبتور الـ
  /// Dio و`DisplayValue` مثلاً).
  ///
  /// `CacheHelper.sharedPreferences` حقل `late`، فقراءته قبل
  /// `CacheHelper.init()` بترمي `LateInitializationError`. في التطبيق الـ
  /// init بيحصل في `main` قبل أي حاجة، بس الدالة دي بتتنادى من أماكن
  /// كتير (ومن التستات) فبنرجع للغة الافتراضية بدل ما نكسر.
  static String get currentCode {
    try {
      final saved = CacheHelper.getData(key: StorageKeys.language)?.toString();
      return supportedCodes.contains(saved) ? saved! : fallbackCode;
    } catch (_) {
      return fallbackCode;
    }
  }

  void changeLanguage(
    BuildContext context,
    Locale locale, {
    String message = '',
  }) {
    if (locale.languageCode == state.languageCode) return;

    CacheHelper.saveData(key: StorageKeys.language, value: locale.languageCode);
    EasyLocalization.of(context)?.setLocale(locale);
    emit(locale);

    // المحتوى الجاي من الـ API بيتترجم في السيرفر عن طريق هيدر
    // `Accept-Language`، فتغيير اللغة لوحده ما بيغيّرش الداتا اللي محمّلة
    // خلاص: الـ `IndexedStack` في اللاي أوت بيخلي كل تاب حيّة بكيوبتس
    // محمّلة بالفعل، فالأسماء والأنواع والأرقام بتفضل بلغة الطلب القديم.
    // إعادة تشغيل الجلسة بتعيد بناء كل الكيوبتس فبتطلب الداتا من جديد
    // باللغة الجديدة — نفس اللي بيحصل عند الدخول/الخروج.
    AppSession.localeChanged(message: message);
  }
}
