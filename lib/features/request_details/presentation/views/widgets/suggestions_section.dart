import 'package:easy_localization/easy_localization.dart';
import 'package:easy_deal/features/request_details/data/models/request_details_model.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_section.dart';

import '../../../../../main_imports.dart';

/// حقول نعم/لا اللي اسمها بينتهي بـ`Suggestions`.
///
/// شرط الظهور: المفتاح موجود في attributes، حتى لو قيمته false أو 0.
/// العرض: بادج أخضر "نعم" لو القيمة true أو 1 أو "1"، وأحمر "لا" غير كده.
class SuggestionsSection extends StatelessWidget {
  const SuggestionsSection({super.key, this.attributes});

  final Attributes? attributes;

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
  static String _label(String key) {
    final known = _labelKeys[key];
    if (known != null) return known.tr();
    final words = key
        .replaceAllMapped(RegExp(r'(?<=[a-z0-9])([A-Z])'), (m) => ' ${m[1]}')
        .trim();
    final humanized =
        words.isEmpty ? key : words[0].toUpperCase() + words.substring(1);
    return humanized.tr();
  }

  static bool isYes(dynamic value) =>
      value == true ||
      value == 1 ||
      value == '1' ||
      (value is String && value.trim().toLowerCase() == 'true');

  static bool hasData(Attributes? attributes) =>
      attributes?.suggestions.isNotEmpty == true;

  @override
  Widget build(BuildContext context) {
    final suggestions = attributes?.suggestions ?? const {};
    if (suggestions.isEmpty) return const SizedBox.shrink();

    return RequestSection(
      title: LangKeys.brokerSuggestionsSection.tr(),
      child: InfoCard(
        children: [
          for (final entry in suggestions.entries)
            _SuggestionRow(title: _label(entry.key), isYes: isYes(entry.value)),
        ],
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({required this.title, required this.isYes});

  final String title;
  final bool isYes;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xffD8E1FF))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 13, color: Color(0xff888888)),
            ),
          ),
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
    // نفس ألوان FinishingBadge (أخضر للتشطيب الكامل، أحمر للطوب الأحمر)
    final background = isYes ? const Color(0xffD5F8E9) : const Color(0xffFFE0E0);
    final foreground = isYes ? const Color(0xff15966B) : const Color(0xffD83232);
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
