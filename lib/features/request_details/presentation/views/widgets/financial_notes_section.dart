import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../../requests/data/config/request_rules.dart';
import '../../../data/config/recommended_fields.dart';
import '../../../data/models/request_details_model.dart';
import 'request_section.dart';
import 'suggestion_row.dart';

typedef _Kind = RecommendedFieldKind;

/// المالية والملاحظات: القسم بيظهر لو حقل واحد على الأقل فيه قيمة.
/// الأسعار بتتعرض منسّقة ومعاها "جنيه"، والصفر بيخفي الصف.
class FinancialNotesSection extends StatelessWidget {
  const FinancialNotesSection({super.key, this.attributes, this.requestType});

  final Attributes? attributes;

  /// `request.type`: عنوان unitPrice بيتغير لو الطلب rent_out
  final String? requestType;

  /// حقل نعم/لا بيتعرض هنا جنب سعر الوحدة
  static const String unitPriceSuggestionsKey = 'unitPriceSuggestions';

  static const List<RecommendedField> _paymentFields = [
    RecommendedField(
      'paymentMethod',
      LangKeys.requiredPaymentPlan,
      _Kind.enumLabel,
    ),
    RecommendedField(
      'installmentPrice',
      LangKeys.installmentPrice,
      _Kind.price,
    ),
    RecommendedField('cashPrice', 'Cash Price', _Kind.price),
  ];

  static const List<RecommendedField> _priceFields = [
    RecommendedField('totalPriceInCash', LangKeys.totalPriceCash, _Kind.price),
    RecommendedField(
      'pricePerMeterInCash',
      LangKeys.pricePerMeterCash,
      _Kind.price,
    ),
    RecommendedField(
      'totalPriceInInstallment',
      LangKeys.totalPriceInstallment,
      _Kind.price,
    ),
    RecommendedField(
      'pricePerMeterInInstallment',
      LangKeys.pricePerMeterInstallment,
      _Kind.price,
    ),
    RecommendedField('dailyRent', LangKeys.dailyRent, _Kind.price),
    RecommendedField('monthlyRent', LangKeys.monthlyRent, _Kind.price),
    RecommendedField('askingPrice', LangKeys.askingPrice, _Kind.price),
    RecommendedField('requestedOver', LangKeys.requiredIncrease, _Kind.price),
    RecommendedField('notes', LangKeys.otherNotes),
    RecommendedField('caption', LangKeys.description),
  ];

  /// عنوان unitPrice: "قيمة الإيجار المطلوب" لو الطلب rent_out، و"سعر
  /// الوحدة" في غير كده.
  static RecommendedField _unitPriceField(String? requestType) =>
      RecommendedField(
        'unitPrice',
        RequestRules.isRentOut(requestType)
            ? LangKeys.requiredRentValue
            : LangKeys.unitPrice,
        _Kind.price,
      );

  static String? _expensesText(BuildContext context, Attributes? attributes) {
    final expenses = RecommendedFields.optionLabels(
      context,
      attributes?.otherExpenses,
    );
    return expenses.isEmpty ? null : expenses.join(LangKeys.listSeparator.tr());
  }

  static List<Widget?> _rows(
    BuildContext context,
    Attributes? attributes,
    String? requestType,
  ) {
    final raw = attributes?.raw;
    return [
      ...fieldRows(context, raw, [
        ..._paymentFields,
        _unitPriceField(requestType),
      ]),
      SuggestionRow.optional(attributes?.suggestions, unitPriceSuggestionsKey),
      ...fieldRows(context, raw, _priceFields),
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
  }) => hasVisibleRows(_rows(context, attributes, requestType));

  @override
  Widget build(BuildContext context) {
    return RequestSection(
      title: LangKeys.financesAndNotes.tr(),
      child: InfoCard(children: _rows(context, attributes, requestType)),
    );
  }
}
