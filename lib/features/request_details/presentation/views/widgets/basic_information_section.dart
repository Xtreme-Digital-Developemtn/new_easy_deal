import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../../add_property/data/config/ap_options.dart';
import '../../../../requests/data/config/request_translations.dart';
import '../../../data/config/display_value.dart';
import '../../../data/models/request_details_model.dart';
import 'request_section.dart';

/// المعلومات الأساسية: ظاهرة دايماً، وكل صف بيختفي لو قيمته مش صالحة.
class BasicInformationSection extends StatelessWidget {
  const BasicInformationSection({super.key, this.data});

  final Data? data;

  static List<Widget?> _rows(BuildContext context, Data? data) {
    final isArabic = context.isArabic;

    Widget? row(
      String titleKey,
      dynamic value,
      String Function(dynamic raw) translate,
    ) => optionalInfoRow(
      title: titleKey.tr(),
      value: DisplayValue.mapped(value, translate),
    );

    String option(dynamic raw) => ApOptions.label(raw?.toString(), isArabic);

    return [
      row(
        LangKeys.operationType,
        data?.type,
        (raw) => RequestTranslations.type(raw, isArabic),
      ),
      row(
        LangKeys.specialization,
        data?.specializationScope,
        (raw) => RequestTranslations.specializationScope(raw, isArabic),
      ),
      row(
        LangKeys.unitType,
        data?.unit,
        (raw) => RequestTranslations.unit(raw, isArabic),
      ),
      row(LangKeys.subUnitType, data?.subUnitType, option),
      row(LangKeys.compoundKind, data?.compoundType, option),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return RequestSection(
      title: LangKeys.basicInformation.tr(),
      child: InfoCard(children: _rows(context, data)),
    );
  }
}
