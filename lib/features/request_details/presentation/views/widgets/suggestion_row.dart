import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../config/request_details_style.dart';
import 'request_section.dart';

/// صف حقل نعم/لا (المفاتيح اللي بتنتهي بـ`Suggestions`): بادج أخضر "نعم" لو
/// القيمة true أو 1 أو "1"، وأحمر "لا" غير كده.
class SuggestionRow extends StatelessWidget {
  const SuggestionRow({super.key, required this.title, required this.isYes});

  SuggestionRow.of(String suggestionKey, dynamic value, {super.key})
    : title = labelOf(suggestionKey),
      isYes = isYesValue(value);

  final String title;
  final bool isYes;

  /// الصف بيظهر لو المفتاح موجود في [suggestions] حتى لو قيمته false/0
  static Widget? optional(Map<String, dynamic>? suggestions, String key) =>
      suggestions != null && suggestions.containsKey(key)
      ? SuggestionRow.of(key, suggestions[key])
      : null;

  /// مفاتيح الترجمة الموجودة لكل حقل معروف (نفس نصوص شاشة إنشاء الطلب).
  static const Map<String, String> _labelKeys = {
    'areaSuggestions': 'areaSuggestions',
    'buildingAreaSuggestions': 'Building Area Suggestions',
    'locationSuggestions': 'locationSuggestions',
    'unitPriceSuggestions': 'Unit Price Suggestions',
    'unitPriceMonthlySuggestions': 'Monthly Unit Price Suggestions',
    'unitPriceDailySuggestions': 'Daily Unit Price Suggestions',
    'averageUnitPriceMonthlySuggestions': 'Monthly Price Suggestions',
    'averageUnitPriceDailySuggestions': 'Daily Price Suggestions',
  };

  /// أي حقل جديد مش في الخريطة: نحوّل الـcamelCase لكلمات ("rentPriceSuggestions"
  /// ← "Rent Price Suggestions") ونحاول نترجمه.
  static String labelOf(String key) {
    final known = _labelKeys[key];
    if (known != null) return known.tr();
    final words = key
        .replaceAllMapped(RegExp(r'(?<=[a-z0-9])([A-Z])'), (m) => ' ${m[1]}')
        .trim();
    final humanized = words.isEmpty
        ? key
        : words[0].toUpperCase() + words.substring(1);
    return humanized.tr();
  }

  static bool isYesValue(dynamic value) =>
      value == true ||
      value == 1 ||
      value == '1' ||
      (value is String && value.trim().toLowerCase() == 'true');

  @override
  Widget build(BuildContext context) {
    return InfoRowFrame(
      child: Row(
        children: [
          Expanded(child: Text(title, style: RequestDetailsStyles.rowLabel)),
          const SizedBox(width: 12),
          _YesNoBadge(isYes: isYes),
        ],
      ),
    );
  }
}

class _YesNoBadge extends StatelessWidget {
  const _YesNoBadge({required this.isYes});

  final bool isYes;

  @override
  Widget build(BuildContext context) {
    final background = isYes
        ? const Color(0xffD5F8E9)
        : const Color(0xffFFE0E0);
    final foreground = isYes
        ? const Color(0xff15966B)
        : const Color(0xffD83232);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        (isYes ? LangKeys.suggestionYes : LangKeys.suggestionNo).tr(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}
