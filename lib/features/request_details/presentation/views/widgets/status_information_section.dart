import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../data/config/recommended_fields.dart';
import '../../../data/models/request_details_model.dart';
import 'request_section.dart';

typedef _Kind = RecommendedFieldKind;

/// معلومات الحالة: القسم بيظهر لو حقل واحد على الأقل فيه قيمة.
class StatusInformationSection extends StatelessWidget {
  const StatusInformationSection({super.key, this.attributes});

  final Attributes? attributes;

  static const List<RecommendedField> _fields = [
    // حالة التسليم: immediate_delivery (استلام فوري) / under_construction
    RecommendedField(
      'deliveryStatus',
      LangKeys.deliveryStatus,
      _Kind.enumLabel,
    ),
    RecommendedField('deliveryDate', LangKeys.deliveryDate, _Kind.date),
    RecommendedField(
      'finishingStatus',
      LangKeys.finishingCondition,
      _Kind.enumLabel,
    ),
    RecommendedField(
      'fitOutCondition',
      LangKeys.fitOutCondition,
      _Kind.enumLabel,
    ),
    RecommendedField('legalStatus', LangKeys.legalStatus, _Kind.enumLabel),
    RecommendedField(
      'furnishingStatus',
      LangKeys.furnishingStatus,
      _Kind.enumLabel,
    ),
    RecommendedField(
      'buildingLicense',
      LangKeys.buildingLicense,
      _Kind.enumLabel,
    ),
    RecommendedField(
      'buildingDeadline',
      LangKeys.constructionDuration,
      _Kind.enumLabel,
    ),
    RecommendedField('activity', LangKeys.activity, _Kind.enumLabel),
    RecommendedField('shopActivity', LangKeys.shopActivity, _Kind.enumLabel),
    RecommendedField(
      'financialStatus',
      LangKeys.financialStatus,
      _Kind.enumLabel,
    ),
    RecommendedField('parkingStatus', LangKeys.garage, _Kind.enumLabel),
    RecommendedField('clubStatus', LangKeys.club, _Kind.enumLabel),
  ];

  static List<Widget?> _rows(BuildContext context, Attributes? attributes) =>
      fieldRows(context, attributes?.raw, _fields);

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
