import 'package:easy_localization/easy_localization.dart';
import 'package:easy_deal/features/request_details/data/config/recommended_fields.dart';
import 'package:easy_deal/features/request_details/data/models/request_details_model.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_section.dart';

import '../../../../../main_imports.dart';

/// معلومات الحالة: القسم بيظهر لو حقل واحد على الأقل فيه قيمة.
class StatusInformationSection extends StatelessWidget {
  const StatusInformationSection({super.key, this.attributes});

  final Attributes? attributes;

  static const List<RecommendedField> _fields = [
    // حالة التسليم: immediate_delivery (استلام فوري) / under_construction
    RecommendedField(
        'deliveryStatus', LangKeys.deliveryStatus, RecommendedFieldKind.enumLabel),
    RecommendedField(
        'deliveryDate', LangKeys.deliveryDate, RecommendedFieldKind.date),
    RecommendedField('finishingStatus', LangKeys.finishingCondition,
        RecommendedFieldKind.enumLabel),
    RecommendedField('fitOutCondition', LangKeys.fitOutCondition,
        RecommendedFieldKind.enumLabel),
    RecommendedField(
        'legalStatus', LangKeys.legalStatus, RecommendedFieldKind.enumLabel),
    RecommendedField('furnishingStatus', LangKeys.furnishingStatus,
        RecommendedFieldKind.enumLabel),
    RecommendedField('buildingLicense', LangKeys.buildingLicense,
        RecommendedFieldKind.enumLabel),
    RecommendedField('buildingDeadline', LangKeys.constructionDuration,
        RecommendedFieldKind.enumLabel),
    RecommendedField('activity', LangKeys.activity, RecommendedFieldKind.enumLabel),
    RecommendedField(
        'shopActivity', LangKeys.shopActivity, RecommendedFieldKind.enumLabel),
    RecommendedField('financialStatus', LangKeys.financialStatus,
        RecommendedFieldKind.enumLabel),
    RecommendedField(
        'parkingStatus', LangKeys.garage, RecommendedFieldKind.enumLabel),
    RecommendedField('clubStatus', LangKeys.club, RecommendedFieldKind.enumLabel),
  ];

  static List<Widget?> _rows(BuildContext context, Attributes? attributes) {
    final raw = attributes?.raw ?? const <String, dynamic>{};
    return [
      for (final field in _fields)
        optionalInfoRow(
          title: field.label,
          value: RecommendedFields.display(context, raw, field),
        ),
    ];
  }

  static bool hasData(BuildContext context, Attributes? attributes) =>
      hasVisibleRows(_rows(context, attributes));

  @override
  Widget build(BuildContext context) {
    return RequestSection(
      title: LangKeys.statusInformation.tr(),
      child: InfoCard(children: _rows(context, attributes)),
    );
  }
}
