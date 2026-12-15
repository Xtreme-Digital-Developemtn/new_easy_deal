import '../../../../main_imports.dart';
import '../models/request_details_model.dart';
import 'display_value.dart';
import 'localized_name.dart';

/// اسم المدينة بلغة التطبيق، ولو مش موجود باللغة التانية.
class CityDisplay {
  const CityDisplay._();

  static String? nameOf(BuildContext context, City? city) =>
      DisplayValue.firstValid(
        context.isArabic
            ? [city?.nameAr, city?.nameEn]
            : [city?.nameEn, city?.nameAr],
      );

  /// أسماء المدن من كل الـlocations (من غير تكرار)، أو `null` لو مفيش
  static String? fromLocations(
    BuildContext context,
    List<Locations>? locations,
  ) {
    final names = <String>{
      for (final location in locations ?? const <Locations>[])
        ?nameOf(context, location.city),
    };
    return names.isEmpty ? null : names.join(LocalizedName.separator(context));
  }
}
