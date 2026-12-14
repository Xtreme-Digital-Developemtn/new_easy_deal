import 'package:easy_deal/features/add_property/data/config/ap_options.dart';
import 'package:easy_deal/features/request_details/data/config/display_value.dart';
import 'package:easy_deal/features/request_details/data/config/recommended_fields.dart';
import 'package:easy_deal/features/request_details/data/models/request_details_model.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_section.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/suggestions_section.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';

typedef _Kind = RecommendedFieldKind;

/// صف واحد في قسم "تفاصيل العقار": حقل عادي أو حقل نعم/لا (Suggestions).
class _Spec {
  const _Spec(this.keys, this.labelKey, [this.kind = _Kind.text])
      : sensitive = false,
        suggestionKey = null;

  /// حقل حساس: بيظهر بس لصاحب الطلب أو للوسيط المعيّن
  const _Spec.sensitive(this.keys, this.labelKey, [this.kind = _Kind.text])
      : sensitive = true,
        suggestionKey = null;

  /// حقل نعم/لا: بيظهر لو المفتاح موجود حتى لو قيمته false/0
  const _Spec.suggestion(String this.suggestionKey)
      : keys = const [],
        labelKey = '',
        kind = _Kind.text,
        sensitive = false;

  /// أول مفتاح فيه قيمة هو اللي بيتعرض (الـAPI ساعات بيغيّر الاسم)
  final List<String> keys;
  final String labelKey;
  final RecommendedFieldKind kind;
  final bool sensitive;
  final String? suggestionKey;

  bool get isSuggestion => suggestionKey != null;
}

class PropertyDetailsSection extends StatelessWidget {
  const PropertyDetailsSection({
    super.key,
    this.attributes,
    required this.canViewSensitiveAttributes,
  });

  final Attributes? attributes;
  final bool canViewSensitiveAttributes;

  /// الحقول بنفس ترتيب الويب. المساحات بـ م² والأسعار بـ جنيه.
  static const List<_Spec> _specs = [
    _Spec(['mallName'], LangKeys.mallName),
    _Spec.sensitive(['ownerName'], LangKeys.ownerName),
    _Spec.sensitive(['ownerPhone'], LangKeys.ownerPhone, _Kind.phone),
    _Spec.sensitive(['buildingNumber'], LangKeys.propertyNumber),
    _Spec.sensitive(['unitNumber'], LangKeys.unitNumber),
    _Spec(['floor'], LangKeys.floor, _Kind.enumLabel),
    _Spec(['floorNumber'], LangKeys.floorNumber),
    _Spec(['numberOfFloors'], 'Number of Floors'),
    _Spec(['unitArea'], LangKeys.unitArea, _Kind.area),
    _Spec(['unitAreaMin'], LangKeys.minimumUnitArea, _Kind.area),
    _Spec(['unitAreaMax'], LangKeys.maximumUnitArea, _Kind.area),
    _Spec.suggestion('areaSuggestions'),
    _Spec(['groundArea'], LangKeys.landingArea, _Kind.area),
    _Spec(['groundAreaMin'], 'Ground Area Min', _Kind.area),
    _Spec(['groundAreaMax'], 'Ground Area Max', _Kind.area),
    _Spec(['landArea'], LangKeys.plotArea, _Kind.area),
    _Spec(['landAreaMin'], LangKeys.plotAreaMin, _Kind.area),
    _Spec(['landAreaMax'], LangKeys.plotAreaMax, _Kind.area),
    _Spec(['buildingArea'], LangKeys.buildingArea, _Kind.area),
    _Spec(['buildingAreaMin'], 'Building Area Min', _Kind.area),
    _Spec(['buildingAreaMax'], 'Building Area Max', _Kind.area),
    _Spec.suggestion('buildingAreaSuggestions'),
    _Spec(['rooms'], LangKeys.numberOfRooms),
    // الـAPI بيكتبها bathRooms في الطلبات و bathrooms في الوحدات
    _Spec(['bathRooms', 'bathrooms'], LangKeys.bathrooms),
    _Spec(['gardenArea'], LangKeys.gardenArea, _Kind.area),
    _Spec(['terraceArea'], LangKeys.terraceArea, _Kind.area),
    _Spec(['unitFacing'], LangKeys.unitLocationFromTheFront, _Kind.enumLabel),
    _Spec(['unitView'], LangKeys.view, _Kind.enumLabel),
    _Spec(['unitLayoutStatus'], LangKeys.unitDivisionStatus, _Kind.enumLabel),
    _Spec(['buildingLayoutStatus'], LangKeys.buildingDivisionStatus,
        _Kind.enumLabel),
    _Spec(['groundStatus'], 'Ground Status', _Kind.enumLabel),
    _Spec(['groundLayoutStatus'], LangKeys.landDivisionStatus, _Kind.enumLabel),
    _Spec(['unitDesign'], LangKeys.unitDesign, _Kind.enumLabel),
    _Spec(['unitDescription'], LangKeys.unitDescription, _Kind.enumLabel),
    _Spec(['requiredInsurance'], LangKeys.requiredInsurance, _Kind.enumLabel),
    _Spec(['requiredInsuranceValue'], LangKeys.insuranceValue, _Kind.price),
    _Spec(['rentRecurrence'], LangKeys.rentFrequency, _Kind.enumLabel),
    _Spec(['rentDateMin'], 'Rent Date Min', _Kind.date),
    _Spec(['rentDateMax'], 'Rent Date Max', _Kind.date),
    _Spec(['averageUnitPriceMin'], LangKeys.minimumAverageUnitPrice, _Kind.price),
    _Spec(['averageUnitPriceMax'], LangKeys.maximumAverageUnitPrice, _Kind.price),
    // unitPriceSuggestions بيتعرض في "المالية والملاحظات" جنب سعر الوحدة
    _Spec(['unitPriceDaily'], 'Daily Unit Price', _Kind.price),
    _Spec.suggestion('unitPriceDailySuggestions'),
    _Spec(['unitPriceMonthly'], 'Monthly Unit Price', _Kind.price),
    _Spec.suggestion('unitPriceMonthlySuggestions'),
    _Spec(['averageUnitPriceMonthlyMin'], 'Minimum Average Monthly Rent Price',
        _Kind.price),
    _Spec(['averageUnitPriceMonthlyMax'], 'Maximum Average Monthly Rent Price',
        _Kind.price),
    _Spec.suggestion('averageUnitPriceMonthlySuggestions'),
    _Spec(['averageUnitPriceDailyMin'], 'Minimum Average Daily Rent Price',
        _Kind.price),
    _Spec(['averageUnitPriceDailyMax'], 'Maximum Average Daily Rent Price',
        _Kind.price),
    _Spec.suggestion('averageUnitPriceDailySuggestions'),
  ];

  /// مفاتيح الـSuggestions اللي بتتعرض هنا، فقسم "مقترحات الوسيط" مش بيكررها
  static final Set<String> suggestionKeys = {
    for (final spec in _specs)
      if (spec.isSuggestion) spec.suggestionKey!,
  };

  static String? _value(
    BuildContext context,
    Map<String, dynamic> raw,
    _Spec spec,
  ) {
    for (final key in spec.keys) {
      final value = RecommendedFields.rawValue(raw, key);
      if (value == null) continue;
      // الدور الأرضي ممكن يجي كـ 0 فالصفر هنا قيمة صحيحة
      if (key == 'floor') {
        return DisplayValue.mapped(
          value,
          (v) => ApOptions.label(v?.toString(), context.isArabic),
          zeroIsValid: true,
        );
      }
      final text = RecommendedFields.display(
        context,
        raw,
        RecommendedField(key, spec.labelKey, spec.kind),
      );
      if (text != null) return text;
    }
    return null;
  }

  static List<Widget?> _rows(
    BuildContext context,
    Attributes? attributes,
    bool canViewSensitiveAttributes,
  ) {
    final raw = attributes?.raw ?? const <String, dynamic>{};
    final suggestions = attributes?.suggestions ?? const <String, dynamic>{};
    return [
      for (final spec in _specs)
        if (spec.isSuggestion)
          suggestions.containsKey(spec.suggestionKey)
              ? SuggestionRow(
                  title: SuggestionsSection.label(spec.suggestionKey!),
                  isYes: SuggestionsSection.isYes(suggestions[spec.suggestionKey]),
                )
              : null
        else if (!spec.sensitive || canViewSensitiveAttributes)
          optionalInfoRow(
            title: spec.labelKey.tr(),
            value: _value(context, raw, spec),
          ),
    ];
  }

  /// القسم بيظهر لو حقل واحد على الأقل فيه قيمة (والحساسة مش بتتحسب لو
  /// المستخدم مالوش صلاحية)
  static bool hasData(
    BuildContext context,
    Attributes? attributes, {
    required bool canViewSensitiveAttributes,
  }) =>
      hasVisibleRows(_rows(context, attributes, canViewSensitiveAttributes));

  @override
  Widget build(BuildContext context) {
    return RequestSection(
      title: LangKeys.propertyDetails.tr(),
      child: InfoCard(
        children: _rows(context, attributes, canViewSensitiveAttributes),
      ),
    );
  }
}
