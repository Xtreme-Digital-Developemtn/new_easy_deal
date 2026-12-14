import 'package:easy_deal/features/add_property/data/config/ap_options.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_deal/features/request_details/data/config/display_value.dart';
import 'package:easy_deal/features/request_details/data/config/recommended_fields.dart';
import 'package:easy_deal/features/request_details/data/models/request_details_model.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_section.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/suggestions_section.dart';

import '../../../../../main_imports.dart';

/// المالية والملاحظات: القسم بيظهر لو حقل واحد على الأقل فيه قيمة.
/// الأسعار بتتعرض منسّقة ومعاها "جنيه"، والصفر بيخفي الصف.
class FinancialNotesSection extends StatelessWidget {
  const FinancialNotesSection({super.key, this.attributes, this.requestType});

  final Attributes? attributes;

  /// `request.type`: عنوان unitPrice بيتغير لو الطلب rent_out
  final String? requestType;

  /// عنوان unitPrice: "قيمة الإيجار المطلوب" لو الطلب rent_out، و"سعر
  /// الوحدة" في غير كده.
  static String _unitPriceLabelKey(String? requestType) =>
      requestType?.trim().toLowerCase() == 'rent_out'
          ? LangKeys.requiredRentValue
          : LangKeys.unitPrice;

  /// حقل نعم/لا بيتعرض هنا جنب سعر الوحدة
  static const String unitPriceSuggestionsKey = 'unitPriceSuggestions';

  static const List<RecommendedField> _beforeSuggestion = [
    RecommendedField(
        'paymentMethod', LangKeys.requiredPaymentPlan,
        RecommendedFieldKind.enumLabel),
    RecommendedField(
        'installmentPrice', LangKeys.installmentPrice, RecommendedFieldKind.price),
    RecommendedField('cashPrice', 'Cash Price', RecommendedFieldKind.price),
    RecommendedField('unitPrice', LangKeys.unitPrice, RecommendedFieldKind.price),
  ];

  static const List<RecommendedField> _afterSuggestion = [
    RecommendedField(
        'totalPriceInCash', LangKeys.totalPriceCash, RecommendedFieldKind.price),
    RecommendedField('pricePerMeterInCash', LangKeys.pricePerMeterCash,
        RecommendedFieldKind.price),
    RecommendedField('totalPriceInInstallment', LangKeys.totalPriceInstallment,
        RecommendedFieldKind.price),
    RecommendedField('pricePerMeterInInstallment',
        LangKeys.pricePerMeterInstallment, RecommendedFieldKind.price),
    RecommendedField('dailyRent', LangKeys.dailyRent, RecommendedFieldKind.price),
    RecommendedField(
        'monthlyRent', LangKeys.monthlyRent, RecommendedFieldKind.price),
    RecommendedField(
        'askingPrice', LangKeys.askingPrice, RecommendedFieldKind.price),
    RecommendedField(
        'requestedOver', LangKeys.requiredIncrease, RecommendedFieldKind.price),
    RecommendedField('notes', LangKeys.otherNotes),
    RecommendedField('caption', LangKeys.description),
  ];

  static String? _expensesText(BuildContext context, Attributes? attributes) {
    final expenses = DisplayValue.list(attributes?.otherExpenses)
        .map((e) => ApOptions.label(e, context.isArabic))
        .where((label) => DisplayValue.isValid(label))
        .toList();
    if (expenses.isEmpty) return null;
    return expenses.join(LangKeys.listSeparator.tr());
  }

  static List<Widget?> _fieldRows(
    BuildContext context,
    Map<String, dynamic> raw,
    List<RecommendedField> fields,
  ) =>
      [
        for (final field in fields)
          optionalInfoRow(
            title: field.label,
            value: RecommendedFields.display(context, raw, field),
          ),
      ];

  static List<Widget?> _rows(
    BuildContext context,
    Attributes? attributes,
    String? requestType,
  ) {
    final raw = attributes?.raw ?? const <String, dynamic>{};
    final before = [
      for (final field in _beforeSuggestion)
        field.key == 'unitPrice'
            ? RecommendedField(field.key, _unitPriceLabelKey(requestType), field.kind)
            : field,
    ];
    final suggestions = attributes?.suggestions ?? const <String, dynamic>{};
    return [
      ..._fieldRows(context, raw, before),
      // نعم/لا: بيظهر لو المفتاح موجود حتى لو قيمته false/0
      suggestions.containsKey(unitPriceSuggestionsKey)
          ? SuggestionRow(
              title: SuggestionsSection.label(unitPriceSuggestionsKey),
              isYes: SuggestionsSection.isYes(
                  suggestions[unitPriceSuggestionsKey]),
            )
          : null,
      ..._fieldRows(context, raw, _afterSuggestion),
      optionalInfoRow(
        title: LangKeys.otherExpenses.tr(),
        value: _expensesText(context, attributes),
      ),
    ];
  }

  static bool hasData(
    BuildContext context,
    Attributes? attributes, {
    String? requestType,
  }) =>
      hasVisibleRows(_rows(context, attributes, requestType));

  @override
  Widget build(BuildContext context) {
    return RequestSection(
      title: LangKeys.financesAndNotes.tr(),
      child: InfoCard(children: _rows(context, attributes, requestType)),
    );
  }
}
