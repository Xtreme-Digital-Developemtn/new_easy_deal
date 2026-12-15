import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../data/models/request_details_model.dart';
import 'address_information_section.dart';
import 'financial_notes_section.dart';
import 'property_details_section.dart';
import 'request_section.dart';
import 'suggestion_row.dart';

/// "مقترحات الوسيط": حقول نعم/لا اللي اسمها بينتهي بـ`Suggestions` ومش
/// بتتعرض في أي قسم تاني.
///
/// شرط الظهور: المفتاح موجود في attributes، حتى لو قيمته false أو 0.
class SuggestionsSection extends StatelessWidget {
  const SuggestionsSection({super.key, this.attributes});

  final Attributes? attributes;

  /// المفاتيح اللي ليها صف في قسم تاني فمش بنكررها هنا
  static bool _isShownElsewhere(String key) =>
      key == AddressInformationSection.locationSuggestionsKey ||
      key == FinancialNotesSection.unitPriceSuggestionsKey ||
      PropertyDetailsSection.suggestionKeys.contains(key);

  static Map<String, dynamic> _visible(Attributes? attributes) => {
    for (final entry in (attributes?.suggestions ?? const {}).entries)
      if (!_isShownElsewhere(entry.key)) entry.key: entry.value,
  };

  static bool hasData(Attributes? attributes) =>
      _visible(attributes).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final suggestions = _visible(attributes);
    if (suggestions.isEmpty) return const SizedBox.shrink();

    return RequestSection(
      title: LangKeys.brokerSuggestionsSection.tr(),
      child: InfoCard(
        children: [
          for (final entry in suggestions.entries)
            SuggestionRow.of(entry.key, entry.value),
        ],
      ),
    );
  }
}
