import 'package:easy_localization/easy_localization.dart';
import 'package:easy_deal/features/add_property/data/config/ap_options.dart';
import 'package:easy_deal/features/request_details/data/config/display_value.dart';
import 'package:easy_deal/features/request_details/data/config/recommended_fields.dart';
import 'package:easy_deal/features/request_details/data/models/request_details_model.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_section.dart';

import '../../../../../main_imports.dart';

/// معلومات إضافية: المقاول، إدارة المشروع، الملحقات.
/// القسم بيظهر لو حقل واحد على الأقل فيه قيمة.
class AdditionalInformationSection extends StatelessWidget {
  const AdditionalInformationSection({super.key, this.attributes});

  final Attributes? attributes;

  static const List<RecommendedField> _textFields = [
    RecommendedField('projectConstructor', LangKeys.contractor),
    RecommendedField('projectManagement', LangKeys.projectAdministration),
  ];

  /// الملحقات بعد فلترة العناصر الفاضية وتحويلها لنصوص معروضة
  static List<String> _facilities(BuildContext context, Attributes? attributes) =>
      DisplayValue.list(attributes?.otherAccessories)
          .map((e) => ApOptions.label(e, context.isArabic))
          .where((label) => DisplayValue.isValid(label))
          .toList();

  static List<Widget?> _rows(BuildContext context, Attributes? attributes) {
    final raw = attributes?.raw ?? const <String, dynamic>{};
    final facilities = _facilities(context, attributes);
    return [
      for (final field in _textFields)
        optionalInfoRow(
          title: field.label,
          value: RecommendedFields.display(context, raw, field),
        ),
      facilities.isEmpty ? null : _AccessoriesRow(facilities: facilities),
    ];
  }

  static bool hasData(BuildContext context, Attributes? attributes) =>
      hasVisibleRows(_rows(context, attributes));

  @override
  Widget build(BuildContext context) {
    return RequestSection(
      title: LangKeys.additionalInformation.tr(),
      child: InfoCard(children: _rows(context, attributes)),
    );
  }
}

class _AccessoriesRow extends StatelessWidget {
  const _AccessoriesRow({required this.facilities});

  final List<String> facilities;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xffD8E1FF))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LangKeys.otherAccessories.tr(),
            style: const TextStyle(fontSize: 13, color: Color(0xff888888)),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: facilities.map((e) => _FacilityTag(title: e)).toList(),
          ),
        ],
      ),
    );
  }
}

class _FacilityTag extends StatelessWidget {
  final String title;

  const _FacilityTag({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xffE1F3FF),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        title,
        style: const TextStyle(fontSize: 13, color: Color(0xff44516A)),
      ),
    );
  }
}
