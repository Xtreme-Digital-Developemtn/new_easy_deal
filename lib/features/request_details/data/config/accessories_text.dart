import 'package:easy_localization/easy_localization.dart';

import '../../../../lang/lang_keys.dart';
import 'reply_units_logic.dart';

/// كماليات أخرى من ملف الترجمة: `land_share` => مفتاح "Land Share" =>
/// "حصة أرض". لو مفيش مفتاح بيتعرض الاسم زي ما هو، و`null` لو مفيش كماليات.
String? accessoriesText(Map<String, dynamic> unit) {
  final raw = ReplyUnitsLogic.fieldValue(unit, 'otherAccessories');
  final values = raw is Iterable ? raw : [raw];
  final labels = <String>{
    for (final value in values) ?_label(value?.toString().trim() ?? ''),
  };
  return labels.isEmpty ? null : labels.join(LangKeys.listSeparator.tr());
}

String? _label(String text) {
  if (text.isEmpty || text == 'null') return null;
  final titleKey = text
      .split(RegExp(r'[_\s]+'))
      .where((word) => word.isNotEmpty)
      .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
      .join(' ');
  for (final key in [titleKey, text]) {
    final translated = key.tr();
    if (translated != key) return translated;
  }
  return text;
}
