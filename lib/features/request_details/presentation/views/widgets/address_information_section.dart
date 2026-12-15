import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../data/config/display_value.dart';
import '../../../data/models/request_details_model.dart';
import '../../config/open_external_link.dart';
import '../../config/request_details_style.dart';
import 'request_section.dart';
import 'suggestion_row.dart';

/// معلومات العنوان: اسم الكمبوند، العنوان التفصيلي (حساس)، رابط الموقع،
/// مقترحات الأماكن، اسم القرية. (مقترحات المساحات في "تفاصيل العقار")
///
/// القسم بيظهر لو حقل واحد على الأقل ظاهر. العنوان التفصيلي مش بيتحسب
/// لو المستخدم مالوش صلاحية يشوفه ([canViewSensitiveAttributes]).
class AddressInformationSection extends StatelessWidget {
  const AddressInformationSection({
    super.key,
    this.data,
    required this.canViewSensitiveAttributes,
  });

  final Data? data;
  final bool canViewSensitiveAttributes;

  /// حقل نعم/لا بيتعرض هنا
  static const String locationSuggestionsKey = 'locationSuggestions';

  static List<Widget?> _rows(Data? data, bool canViewSensitiveAttributes) {
    final attributes = data?.attributes;
    final link = DisplayValue.text(attributes?.addressLink);
    return [
      optionalInfoRow(
        title: LangKeys.compoundName.tr(),
        value: DisplayValue.text(attributes?.compoundName),
      ),
      if (canViewSensitiveAttributes)
        optionalInfoRow(
          title: LangKeys.detailedAddress.tr(),
          value: DisplayValue.firstValid([
            data?.detailedAddress,
            attributes?.detailedAddress,
          ]),
        ),
      link == null ? null : _AddressLinkRow(url: link),
      SuggestionRow.optional(attributes?.suggestions, locationSuggestionsKey),
      optionalInfoRow(
        title: LangKeys.villageName.tr(),
        value: DisplayValue.text(attributes?.villageName),
      ),
    ];
  }

  static bool hasData(Data? data, {required bool canViewSensitiveAttributes}) =>
      hasVisibleRows(_rows(data, canViewSensitiveAttributes));

  @override
  Widget build(BuildContext context) {
    return RequestSection(
      title: LangKeys.addressInformation.tr(),
      child: InfoCard(children: _rows(data, canViewSensitiveAttributes)),
    );
  }
}

class _AddressLinkRow extends StatelessWidget {
  const _AddressLinkRow({required this.url});

  final String url;

  Future<void> _open(BuildContext context) {
    final parsed = Uri.tryParse(url);
    final target = (parsed != null && parsed.hasScheme)
        ? parsed
        : Uri.tryParse('https://$url');
    return openExternalLink(
      context,
      target,
      errorKey: LangKeys.cannotOpenLocation,
    );
  }

  @override
  Widget build(BuildContext context) {
    return InfoRowFrame(
      verticalPadding: 10,
      child: Row(
        children: [
          Expanded(
            child: Text(
              LangKeys.locationLink.tr(),
              style: RequestDetailsStyles.rowLabel,
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: () => _open(context),
            icon: const Icon(Icons.map_outlined, size: 16),
            label: Text(LangKeys.viewOnMap.tr()),
            style: OutlinedButton.styleFrom(
              foregroundColor: RequestDetailsColors.navy,
              side: const BorderSide(color: RequestDetailsColors.navy),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
