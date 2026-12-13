import 'package:easy_localization/easy_localization.dart';
import 'package:easy_deal/features/add_property/data/config/ap_options.dart';
import 'package:easy_deal/features/request_details/data/config/display_value.dart';
import 'package:easy_deal/features/request_details/data/models/request_details_model.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_section.dart';

import '../../../../../main_imports.dart';
import '../../../../requests/data/config/request_translations.dart';

class BasicInformationSection extends StatelessWidget {
  const BasicInformationSection({super.key, this.data});

  final Data? data;

  /// نفس الحقول القديمة بنفس الترتيب، بس كل صف بيختفي لو قيمته مش صالحة.
  static List<Widget?> _rows(BuildContext context, Data? data) => [
        optionalInfoRow(
          title: LangKeys.operationType.tr(),
          value: DisplayValue.mapped(
            data?.type,
            (raw) => RequestTranslations.type(raw, context.isArabic),
          ),
        ),
        optionalInfoRow(
          title: LangKeys.specialization.tr(),
          value: DisplayValue.mapped(
            data?.specializationScope,
            (raw) =>
                RequestTranslations.specializationScope(raw, context.isArabic),
          ),
        ),
        optionalInfoRow(
          title: LangKeys.unitType.tr(),
          value: DisplayValue.mapped(
            data?.unit,
            (raw) => RequestTranslations.unit(raw, context.isArabic),
          ),
        ),
        // الاتنين دول بيظهروا بس لو موجودين
        optionalInfoRow(
          title: LangKeys.subUnitType.tr(),
          value: DisplayValue.mapped(
            data?.subUnitType,
            (raw) => ApOptions.label(raw?.toString(), context.isArabic),
          ),
        ),
        optionalInfoRow(
          title: LangKeys.compoundKind.tr(),
          value: DisplayValue.mapped(
            data?.compoundType,
            (raw) => ApOptions.label(raw?.toString(), context.isArabic),
          ),
        ),
      ];

  static bool hasData(BuildContext context, Data? data) =>
      hasVisibleRows(_rows(context, data));

  @override
  Widget build(BuildContext context) {
    return RequestSection(
      title: LangKeys.basicInformation.tr(),
      child: InfoCard(children: _rows(context, data)),
    );
  }
}
