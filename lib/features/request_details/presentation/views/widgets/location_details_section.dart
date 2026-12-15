import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../data/config/area_display.dart';
import '../../../data/config/city_display.dart';
import '../../../data/config/display_value.dart';
import '../../../data/config/sub_area_display.dart';
import '../../../data/models/request_details_model.dart';
import 'request_section.dart';

class LocationDetailsSection extends StatelessWidget {
  const LocationDetailsSection({super.key, this.data});

  final Data? data;

  static List<Widget?> _rows(BuildContext context, List<Locations>? locations) {
    Widget? row(String titleKey, String? value) =>
        optionalInfoRow(title: titleKey.tr(), value: value);

    return [
      row(LangKeys.city, CityDisplay.fromLocations(context, locations)),
      row(
        LangKeys.area,
        DisplayValue.text(AreaDisplay.fromLocations(context, locations)),
      ),
      row(
        LangKeys.subArea,
        DisplayValue.text(SubAreaDisplay.fromLocations(context, locations)),
      ),
      // لو المنطقة الفرعية "أخرى": اسمها المخصص تحتها
      row(
        LangKeys.otherSubAreaName,
        DisplayValue.text(
          SubAreaDisplay.otherNamesFromLocations(context, locations),
        ),
      ),
      // العنوان التفصيلي اتشال من العرض
    ];
  }

  /// القسم بيظهر لو locations مش فاضية
  static bool hasData(Data? data) => data?.locations?.isNotEmpty == true;

  @override
  Widget build(BuildContext context) {
    return RequestSection(
      title: LangKeys.siteDetails.tr(),
      child: InfoCard(children: _rows(context, data?.locations)),
    );
  }
}
