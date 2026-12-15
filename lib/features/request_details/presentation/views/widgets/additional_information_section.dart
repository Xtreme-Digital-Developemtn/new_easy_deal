import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../data/config/recommended_fields.dart';
import '../../../data/models/request_details_model.dart';
import '../../config/request_details_style.dart';
import 'request_section.dart';

/// معلومات إضافية: المقاول، إدارة المشروع، الملحقات.
/// القسم بيظهر لو حقل واحد على الأقل فيه قيمة.
class AdditionalInformationSection extends StatelessWidget {
  const AdditionalInformationSection({super.key, this.attributes});

  final Attributes? attributes;

  static const List<RecommendedField> _textFields = [
    RecommendedField('projectConstructor', LangKeys.contractor),
    RecommendedField('projectManagement', LangKeys.projectAdministration),
  ];

  static List<Widget?> _rows(BuildContext context, Attributes? attributes) {
    final accessories = RecommendedFields.optionLabels(
      context,
      attributes?.otherAccessories,
    );
    return [
      ...fieldRows(context, attributes?.raw, _textFields),
      accessories.isEmpty ? null : _AccessoriesRow(accessories: accessories),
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
  const _AccessoriesRow({required this.accessories});

  final List<String> accessories;

  @override
  Widget build(BuildContext context) {
    return InfoRowFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LangKeys.otherAccessories.tr(),
            style: RequestDetailsStyles.rowLabel,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final title in accessories) _AccessoryTag(title)],
          ),
        ],
      ),
    );
  }
}

class _AccessoryTag extends StatelessWidget {
  const _AccessoryTag(this.title);

  final String title;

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
