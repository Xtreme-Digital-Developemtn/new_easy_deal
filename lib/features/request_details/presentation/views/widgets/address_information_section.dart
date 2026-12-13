import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easy_deal/features/request_details/data/config/display_value.dart';
import 'package:easy_deal/features/request_details/data/models/request_details_model.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_section.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/suggestions_section.dart';

import '../../../../../main_imports.dart';

/// معلومات العنوان: اسم الكمبوند، العنوان التفصيلي (حساس)، رابط الموقع،
/// مقترحات الأماكن، اسم القرية، مقترحات المساحات.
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

  static String? _detailedAddress(Data? data) => DisplayValue.text(
        DisplayValue.firstValid([
          data?.detailedAddress,
          data?.attributes?.detailedAddress,
        ]),
      );

  static String? _addressLink(Data? data) =>
      DisplayValue.text(data?.attributes?.addressLink);

  /// صف نعم/لا: بيظهر لو المفتاح موجود في attributes حتى لو قيمته false/0
  static Widget? _suggestionRow(Data? data, String key) {
    final suggestions = data?.attributes?.suggestions ?? const {};
    if (!suggestions.containsKey(key)) return null;
    return SuggestionRow(
      title: SuggestionsSection.label(key),
      isYes: SuggestionsSection.isYes(suggestions[key]),
    );
  }

  static List<Widget?> _rows(Data? data, bool canViewSensitiveAttributes) {
    final link = _addressLink(data);
    return [
      optionalInfoRow(
        title: LangKeys.compoundName.tr(),
        value: DisplayValue.text(data?.attributes?.compoundName),
      ),
      if (canViewSensitiveAttributes)
        optionalInfoRow(
          title: LangKeys.detailedAddress.tr(),
          value: _detailedAddress(data),
        ),
      link == null ? null : _AddressLinkRow(url: link),
      _suggestionRow(data, 'locationSuggestions'),
      optionalInfoRow(
        title: LangKeys.villageName.tr(),
        value: DisplayValue.text(data?.attributes?.villageName),
      ),
      _suggestionRow(data, 'areaSuggestions'),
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

  Future<void> _open(BuildContext context) async {
    final parsed = Uri.tryParse(url);
    final target = (parsed != null && parsed.hasScheme)
        ? parsed
        : Uri.tryParse('https://$url');
    var opened = false;
    if (target != null) {
      try {
        opened = await launchUrl(target, mode: LaunchMode.externalApplication);
      } catch (_) {}
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(LangKeys.cannotOpenLocation.tr())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xffD8E1FF)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              LangKeys.locationLink.tr(),
              style: const TextStyle(fontSize: 13, color: Color(0xff888888)),
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: () => _open(context),
            icon: const Icon(Icons.map_outlined, size: 16),
            label: Text(LangKeys.viewOnMap.tr()),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xff202477),
              side: const BorderSide(color: Color(0xff202477)),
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
