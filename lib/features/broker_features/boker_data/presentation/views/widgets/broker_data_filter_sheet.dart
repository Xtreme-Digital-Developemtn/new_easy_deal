import 'package:easy_localization/easy_localization.dart';
import 'package:easy_deal/core/utils/toast/toast.dart';
import 'package:easy_deal/features/add_property/data/config/ap_options.dart';
import 'package:easy_deal/features/assign_to_broker/presentation/views/widgets/broker_text_helper.dart';
import '../../../../../../main_imports.dart';

class BrokerDataBasicFilterResult {
  final String? compoundType;
  final String? unitOperation;
  final String? unitType;

  const BrokerDataBasicFilterResult({
    this.compoundType,
    this.unitOperation,
    this.unitType,
  });

  bool get hasFilters =>
      compoundType != null || unitOperation != null || unitType != null;

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    if (compoundType != null) params['compoundType'] = compoundType;
    if (unitOperation != null) params['unitOperation'] = unitOperation;
    if (unitType != null) params['unitType'] = unitType;
    return params;
  }
}

class BrokerDataAdvancedFilterResult {
  final String? compoundType;
  final String? unitOperation;
  final String? unitType;
  final int? city;
  final int? area;
  final String? view;
  final int? areaFrom;
  final int? areaTo;
  final int? priceFrom;
  final int? priceTo;

  const BrokerDataAdvancedFilterResult({
    this.compoundType,
    this.unitOperation,
    this.unitType,
    this.city,
    this.area,
    this.view,
    this.areaFrom,
    this.areaTo,
    this.priceFrom,
    this.priceTo,
  });

  bool get hasFilters =>
      compoundType != null ||
      unitOperation != null ||
      unitType != null ||
      city != null ||
      area != null ||
      view != null ||
      areaFrom != null ||
      areaTo != null ||
      priceFrom != null ||
      priceTo != null;

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    if (compoundType != null) params['compoundType'] = compoundType;
    if (unitOperation != null) params['unitOperation'] = unitOperation;
    if (unitType != null) params['unitType'] = unitType;
    if (city != null) params['city'] = city;
    if (area != null) params['area'] = area;
    if (view != null) params['view'] = view;
    if (areaFrom != null) params['areaFrom'] = areaFrom;
    if (areaTo != null) params['areaTo'] = areaTo;
    if (priceFrom != null) params['priceFrom'] = priceFrom;
    if (priceTo != null) params['priceTo'] = priceTo;
    return params;
  }
}

final _compoundOptions = [
  'inside_compound',
  'outside_compound',
];

final _operationOptions = [
  'sell',
  'rent_out',
];

// Unit types, kept identical to the web stepper modal
// (/broker/stepper-modal → "اختر نوع الوحدة"): same values, same order,
// same labels. The web narrows the list by compound type + operation, so the
// four lists below mirror its outsideCompound / insideCompound /
// RentalOutsideCompound / RentalInsideCompound arrays one to one.
const _outsideCompoundSellUnitTypes = [
  // Residential
  'apartments',
  'duplexes',
  'studios',
  'penthouses',
  'basements',
  'roofs',
  // Villas
  'villas',
  'residential_buildings',
  // Commercial / administrative
  'administrative_units',
  'medical_clinics',
  'commercial_stores',
  'pharmacies',
  'commercial_administrative_buildings',
  // Industrial and lands
  'warehouse_lands',
  'factory_lands',
  'residential_lands',
  'commercial_administrative_lands',
  // Chalets and vacation villas
  'chalets',
  'vacation_villa',
];

const _insideCompoundSellUnitTypes = [
  // Residential
  'apartments',
  'duplexes',
  'studios',
  'penthouses',
  // Villas
  'i_villa',
  'standalone_villas',
  'town_houses',
  'twin_houses',
  // Commercial / administrative
  'administrative_units',
  'medical_clinics',
  'commercial_stores',
  'pharmacies',
  'commercial_administrative_buildings',
  // Chalets and vacation villas
  'chalets',
  'vacation_villa',
];

const _outsideCompoundRentUnitTypes = [
  'hotels',
  // Residential
  'apartments',
  'duplexes',
  'studios',
  'penthouses',
  'basements',
  'roofs',
  // Villas
  'villas',
  'residential_buildings',
  // Commercial / administrative
  'administrative_units',
  'medical_clinics',
  'commercial_stores',
  'pharmacies',
  'commercial_administrative_buildings',
  // Chalets and vacation villas
  'chalets',
  'vacation_villa',
  // Industrial
  'warehouse_lands',
  'factory_lands',
];

const _insideCompoundRentUnitTypes = [
  'hotels',
  // Residential
  'apartments',
  'duplexes',
  'studios',
  'penthouses',
  // Villas
  'i_villa',
  'twin_houses',
  'town_houses',
  'standalone_villas',
  // Commercial / administrative
  'administrative_units',
  'medical_clinics',
  'commercial_stores',
  'pharmacies',
  'commercial_administrative_buildings',
  // Chalets and vacation villas
  'chalets',
  'vacation_villa',
];

/// Every unit type, in the web's grouped order. Shown while the compound type
/// or the operation has not been picked yet, exactly as the web does.
const _allUnitTypeOptions = [
  // Residential
  'apartments',
  'duplexes',
  'studios',
  'penthouses',
  'basements',
  'roofs',
  // Villas
  'i_villa',
  'town_houses',
  'twin_houses',
  'standalone_villas',
  'villas',
  'residential_buildings',
  // Commercial / administrative
  'administrative_units',
  'medical_clinics',
  'commercial_stores',
  'pharmacies',
  'commercial_administrative_buildings',
  // Industrial and lands
  'warehouse_lands',
  'factory_lands',
  'residential_lands',
  'commercial_administrative_lands',
  // Vacation units
  'chalets',
  'vacation_villa',
  'hotels',
];

/// The unit types the web offers for the chosen compound type + operation.
List<String> _unitTypeOptionsFor(String? compoundType, String? operation) {
  if (compoundType == 'outside_compound') {
    if (operation == 'sell') return _outsideCompoundSellUnitTypes;
    if (operation == 'rent_out') return _outsideCompoundRentUnitTypes;
  } else if (compoundType == 'inside_compound') {
    if (operation == 'sell') return _insideCompoundSellUnitTypes;
    if (operation == 'rent_out') return _insideCompoundRentUnitTypes;
  }
  return _allUnitTypeOptions;
}

/// Drops the chosen unit type when the new compound type / operation no longer
/// offers it, so the dropdown never holds a value that is not in its list.
String? _keepUnitType(String? unitType, String? compoundType, String? operation) {
  if (unitType == null) return null;
  return _unitTypeOptionsFor(compoundType, operation).contains(unitType)
      ? unitType
      : null;
}


final _viewOptions = [
  'water_view',
  'gardens_and_landscape',
  'street',
  'entertainment_area',
  'garden',
  'main_street',
  'square',
  'side_street',
  'rear_view',
  'swimming_pool',
  'all_of_the_above',
];

// ==================== Basic Filter Sheet ====================

Future<BrokerDataBasicFilterResult?> showBrokerDataBasicFilterSheet(
  BuildContext context,
  BrokerDataBasicFilterResult? currentFilters,
) async {
  var selectedCompoundType = currentFilters?.compoundType;
  var selectedUnitOperation = currentFilters?.unitOperation;
  var selectedUnitType = currentFilters?.unitType;

  return showModalBottomSheet<BrokerDataBasicFilterResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(20.0.r)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                      left: 20.w,
                      right: 20.w,
                      top: 20.h,
                      bottom: MediaQuery.of(context).viewInsets.bottom +
                          20.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 45.w,
                            height: 5.h,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                        ),
                        Gap(20.h),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(LangKeys.quickFilter.tr(),
                                style: AppStyles.black20Bold),
                            if (currentFilters != null &&
                                currentFilters.hasFilters)
                              InkWell(
                                onTap: () => setState(() {
                                  selectedCompoundType = null;
                                  selectedUnitOperation = null;
                                  selectedUnitType = null;
                                }),
                                child: Text(LangKeys.clearAll.tr(),
                                    style: AppStyles.primary14Medium),
                              ),
                          ],
                        ),
                        Gap(24.h),

                        _buildDropdown(
                          label: LangKeys.compoundType.tr(),
                          value: selectedCompoundType,
                          items: _compoundOptions,
                          displayFn: (v) =>
                              BrokerTextHelper.projectTypeText(v),
                          onChanged: (v) => setState(() {
                            selectedCompoundType = v;
                            selectedUnitType = _keepUnitType(
                                selectedUnitType, v, selectedUnitOperation);
                          }),
                        ),
                        Gap(16.h),

                        _buildDropdown(
                          label: LangKeys.operationType.tr(),
                          value: selectedUnitOperation,
                          items: _operationOptions,
                          displayFn: (v) => _operationText(context, v),
                          onChanged: (v) => setState(() {
                            selectedUnitOperation = v;
                            selectedUnitType = _keepUnitType(
                                selectedUnitType, selectedCompoundType, v);
                          }),
                        ),
                        Gap(16.h),

                        _buildDropdown(
                          label: LangKeys.unitType.tr(),
                          value: selectedUnitType,
                          items: _unitTypeOptionsFor(
                              selectedCompoundType, selectedUnitOperation),
                          displayFn: (v) => BrokerTextHelper.unitTypeText(v),
                          onChanged: (v) => setState(
                              () => selectedUnitType = v),
                        ),
                        Gap(24.h),
                      ],
                    ),
                  ),
                ),
                _buildBottomButtons(
                  onReset: () => Navigator.pop(
                      context, const BrokerDataBasicFilterResult()),
                  onApply: () {
                    final result = BrokerDataBasicFilterResult(
                      compoundType: selectedCompoundType,
                      unitOperation: selectedUnitOperation,
                      unitType: selectedUnitType,
                    );
                    Navigator.pop(context, result);
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

// ==================== Advanced Filter Sheet ====================

Future<BrokerDataAdvancedFilterResult?> showBrokerDataAdvancedFilterSheet(
  BuildContext context,
  BrokerDataAdvancedFilterResult? currentFilters, {
  List<Map<String, dynamic>> cities = const [],
  Future<List<Map<String, dynamic>>> Function(int cityId)? loadAreas,
}) async {
  var selectedCompoundType = currentFilters?.compoundType;
  var selectedUnitOperation = currentFilters?.unitOperation;
  var selectedUnitType = currentFilters?.unitType;
  int? selectedCity = currentFilters?.city;
  int? selectedArea = currentFilters?.area;
  var selectedView = currentFilters?.view;
  final areaFromController = TextEditingController(
    text: currentFilters?.areaFrom?.toString() ?? '',
  );
  final areaToController = TextEditingController(
    text: currentFilters?.areaTo?.toString() ?? '',
  );
  final priceFromController = TextEditingController(
    text: currentFilters?.priceFrom?.toString() ?? '',
  );
  final priceToController = TextEditingController(
    text: currentFilters?.priceTo?.toString() ?? '',
  );
  List<Map<String, dynamic>> loadedAreas = [];
  var areasLoading = false;
  final cityIds = cities.map((c) => c['id'] as int).toSet().toList();
  if (selectedCity != null && !cityIds.contains(selectedCity)) {
    selectedCity = null;
    selectedArea = null;
  }

  // لو فيه مدينة متفلترة من قبل، بنجيب مناطقها قبل ما نفتح النافذة؛ من غير
  // كده قائمة المنطقة بتفتح فاضية والاختيار القديم مابيظهرش فيها.
  if (selectedCity != null && loadAreas != null) {
    loadedAreas = await loadAreas(selectedCity);
    final loadedIds = loadedAreas.map((a) => a['id'] as int).toSet();
    if (selectedArea != null && !loadedIds.contains(selectedArea)) {
      selectedArea = null;
    }
  }
  if (!context.mounted) return null;

  return showModalBottomSheet<BrokerDataAdvancedFilterResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          final currentCityIds =
              cities.map((c) => c['id'] as int).toSet().toList();
          final areaIds =
              loadedAreas.map((a) => a['id'] as int).toSet().toList();
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(20.0.r)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                      left: 20.w,
                      right: 20.w,
                      top: 20.h,
                      bottom: MediaQuery.of(context).viewInsets.bottom +
                          20.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 45.w,
                            height: 5.h,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                        ),
                        Gap(20.h),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(LangKeys.advancedFilter.tr(),
                                style: AppStyles.black20Bold),
                            if (currentFilters != null &&
                                currentFilters.hasFilters)
                              InkWell(
                                onTap: () => setState(() {
                                  selectedCompoundType = null;
                                  selectedUnitOperation = null;
                                  selectedUnitType = null;
                                  selectedCity = null;
                                  selectedArea = null;
                                  selectedView = null;
                                  areaFromController.clear();
                                  areaToController.clear();
                                  priceFromController.clear();
                                  priceToController.clear();
                                }),
                                child: Text(LangKeys.clearAll.tr(),
                                    style: AppStyles.primary14Medium),
                              ),
                          ],
                        ),
                        Gap(24.h),

                        _buildDropdown(
                          label: LangKeys.compoundType.tr(),
                          value: selectedCompoundType,
                          items: _compoundOptions,
                          displayFn: (v) =>
                              BrokerTextHelper.projectTypeText(v),
                          onChanged: (v) => setState(() {
                            selectedCompoundType = v;
                            selectedUnitType = _keepUnitType(
                                selectedUnitType, v, selectedUnitOperation);
                          }),
                        ),
                        Gap(16.h),

                        _buildDropdown(
                          label: LangKeys.operationType.tr(),
                          value: selectedUnitOperation,
                          items: _operationOptions,
                          displayFn: (v) => _operationText(context, v),
                          onChanged: (v) => setState(() {
                            selectedUnitOperation = v;
                            selectedUnitType = _keepUnitType(
                                selectedUnitType, selectedCompoundType, v);
                          }),
                        ),
                        Gap(16.h),

                        _buildDropdown(
                          label: LangKeys.unitType.tr(),
                          value: selectedUnitType,
                          items: _unitTypeOptionsFor(
                              selectedCompoundType, selectedUnitOperation),
                          displayFn: (v) => BrokerTextHelper.unitTypeText(v),
                          onChanged: (v) => setState(
                              () => selectedUnitType = v),
                        ),
                        Gap(16.h),

                        // City
                        _buildDropdown<int>(
                          label: LangKeys.city.tr(),
                          value: currentCityIds.contains(selectedCity)
                              ? selectedCity
                              : null,
                          items: currentCityIds,
                          hintText: currentCityIds.isEmpty
                              ? LangKeys.citiesNotLoaded.tr()
                              : null,
                          displayFn: (id) {
                            // كانت `name_ar` لوحدها فأسماء المدن كانت
                            // بتفضل عربي في الواجهة الإنجليزية.
                            final city = cities.firstWhere(
                              (c) => c['id'] == id,
                              orElse: () => {'name_ar': id.toString()},
                            );
                            final name = context.localizedNameFromMap(
                                Map<String, dynamic>.from(city));
                            return name.isNotEmpty ? name : id.toString();
                          },
                          onChanged: (v) async {
                            selectedCity = v;
                            selectedArea = null;
                            loadedAreas.clear();
                            if (v == null || loadAreas == null) {
                              setState(() {});
                              return;
                            }
                            setState(() => areasLoading = true);
                            final areas = await loadAreas(v);
                            // ممكن تكون النافذة اتقفلت وإحنا بنحمّل.
                            if (!context.mounted) return;
                            loadedAreas.addAll(areas);
                            setState(() => areasLoading = false);
                          },
                        ),
                        Gap(16.h),

                        // Area
                        _buildDropdown<int>(
                          label: LangKeys.area.tr(),
                          value: areaIds.contains(selectedArea)
                              ? selectedArea
                              : null,
                          items: areaIds,
                          loading: areasLoading,
                          hintText: areasLoading
                              ? LangKeys.loadingAreas.tr()
                              : selectedCity == null
                                  ? LangKeys.selectCityFirst.tr()
                                  : null,
                          displayFn: (id) {
                            // نفس مشكلة المدن: `name_ar` لوحدها.
                            final area = loadedAreas.firstWhere(
                              (a) => a['id'] == id,
                              orElse: () => {'name_ar': id.toString()},
                            );
                            final name = context.localizedNameFromMap(
                                Map<String, dynamic>.from(area));
                            return name.isNotEmpty ? name : id.toString();
                          },
                          onChanged: (v) =>
                              setState(() => selectedArea = v),
                        ),
                        Gap(16.h),

                        _buildDropdown(
                          label: LangKeys.view.tr(),
                          value: selectedView,
                          items: _viewOptions,
                          displayFn: (v) => _viewText(context, v),
                          onChanged: (v) =>
                              setState(() => selectedView = v),
                        ),
                        Gap(16.h),

                        Text(LangKeys.areaSqm.tr(),
                            style: AppStyles.black16SemiBold),
                        Gap(8.h),
                        Row(
                          children: [
                            Expanded(
                              child: _buildNumberField(
                                label: LangKeys.rangeFrom.tr(),
                                controller: areaFromController,
                              ),
                            ),
                            Gap(12.w),
                            Expanded(
                              child: _buildNumberField(
                                label: LangKeys.rangeTo.tr(),
                                controller: areaToController,
                              ),
                            ),
                          ],
                        ),
                        Gap(16.h),

                        Text(LangKeys.priceEgp.tr(),
                            style: AppStyles.black16SemiBold),
                        Gap(8.h),
                        Row(
                          children: [
                            Expanded(
                              child: _buildNumberField(
                                label: LangKeys.rangeFrom.tr(),
                                controller: priceFromController,
                              ),
                            ),
                            Gap(12.w),
                            Expanded(
                              child: _buildNumberField(
                                label: LangKeys.rangeTo.tr(),
                                controller: priceToController,
                              ),
                            ),
                          ],
                        ),
                        Gap(24.h),
                      ],
                    ),
                  ),
                ),
                _buildBottomButtons(
                  onReset: () => Navigator.pop(
                      context, const BrokerDataAdvancedFilterResult()),
                  onApply: () {
                    final areaFrom = int.tryParse(areaFromController.text);
                    final areaTo = int.tryParse(areaToController.text);
                    final priceFrom = int.tryParse(priceFromController.text);
                    final priceTo = int.tryParse(priceToController.text);

                    // مدى مقلوب (من > إلى) بيرجّع نتايج فاضية من غير أي
                    // سبب واضح، فبنمنعه ونفضل في النافذة.
                    if (areaFrom != null && areaTo != null && areaFrom > areaTo) {
                      Toast.showErrorToast(
                        msg: LangKeys.minAreaAboveMax.tr(),
                        context: context,
                      );
                      return;
                    }
                    if (priceFrom != null && priceTo != null && priceFrom > priceTo) {
                      Toast.showErrorToast(
                        msg: LangKeys.minPriceAboveMax.tr(),
                        context: context,
                      );
                      return;
                    }

                    final result = BrokerDataAdvancedFilterResult(
                      compoundType: selectedCompoundType,
                      unitOperation: selectedUnitOperation,
                      unitType: selectedUnitType,
                      city: selectedCity,
                      area: selectedArea,
                      view: selectedView,
                      areaFrom: areaFrom,
                      areaTo: areaTo,
                      priceFrom: priceFrom,
                      priceTo: priceTo,
                    );
                    Navigator.pop(context, result);
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

// ==================== Shared Widgets ====================

Widget _buildBottomButtons({
  required VoidCallback onReset,
  required VoidCallback onApply,
}) {
  return Container(
    padding: EdgeInsets.all(16.r),
    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, -4),
        ),
      ],
    ),
    child: SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            Expanded(
              child: CustomButton(
                text: LangKeys.resetFilters.tr(),
                gradientColors: false,
                color: Colors.white,
                textColor: AppColors.primaryDark,
                borderColor:
                    BorderSide(color: AppColors.primaryDark),
                onPressed: onReset,
              ),
            ),
            Gap(12.w),
            Expanded(
              child: CustomButton(
                text: LangKeys.apply.tr(),
                onPressed: onApply,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _buildDropdown<T>({
  required String label,
  required T? value,
  required List<T> items,
  required String Function(T) displayFn,
  required void Function(T?) onChanged,
  // [hintText] بتوضح سبب إن القائمة فاضية (مثلاً: اختر المدينة الأول)،
  // و[loading] بتظهر مؤشّر وإحنا بنجيب العناصر من السيرفر.
  String? hintText,
  bool loading = false,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppStyles.black16SemiBold),
          if (value != null)
            GestureDetector(
              onTap: () => onChanged(null),
              child: Row(
                children: [
                  Text(LangKeys.clearSelection.tr(),
                      style: AppStyles.primary14Medium),
                  Gap(4.w),
                  Icon(Icons.close,
                      size: 16.sp, color: AppColors.primaryDark),
                ],
              ),
            ),
        ],
      ),
      Gap(8.h),
      Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            // لو القيمة المحفوظة مش موجودة في القائمة الحالية (مثلاً نوع وحدة
            // مش متاح للعملية المختارة) نعرض الـ hint بدل ما الـ dropdown يقع.
            value: items.contains(value) ? value : null,
            isExpanded: true,
            hint: Row(
              children: [
                if (loading) ...[
                  SizedBox(
                    width: 14.w,
                    height: 14.w,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  ),
                  Gap(8.w),
                ],
                Flexible(
                  child: Text(
                    hintText ?? LangKeys.selectAll.tr(),
                    style: AppStyles.black14Medium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            items: [
              DropdownMenuItem<T>(
                value: null,
                child: Text(LangKeys.clearSelection.tr(),
                    style: AppStyles.black14Medium),
              ),
              ...items.map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(displayFn(item),
                      style: AppStyles.black14Medium),
                ),
              ),
            ],
            onChanged: onChanged,
          ),
        ),
      ),
    ],
  );
}

Widget _buildNumberField({
  required String label,
  required TextEditingController controller,
}) {
  return TextField(
    controller: controller,
    keyboardType: TextInputType.number,
    // من غير الفلتر ده ممكن يتكتب حروف أو فاصلة عشرية، و int.tryParse
    // بترجّع null فالفلتر كان بيتجاهل بالصمت.
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: InputDecoration(
      hintText: label,
      hintStyle: AppStyles.black14Medium.copyWith(
        color: Colors.grey,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
        borderSide: BorderSide(color: AppColors.primaryDark),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 12.w,
        vertical: 12.h,
      ),
    ),
    style: AppStyles.black14Medium,
  );
}

/// نوع العملية والإطلالة بييجوا من الـ API كقيم إنجليزية ثابتة
/// (`sell`, `water_view` ...).
///
/// كانت الترجمة هنا عربي ثابت في `switch` خاص بالملف ده، فالفلتر كان بيفضل
/// عربي في الواجهة الإنجليزية. `ApOptions` هي نفس الجدول اللي بتستخدمه
/// إضافة العقار وتفاصيل الطلب، فبنعتمد عليها عشان نفس القيمة تتعرض بنفس
/// الكلام في كل الشاشات.
String _operationText(BuildContext context, String value) =>
    ApOptions.label(value, context.isArabic);

String _viewText(BuildContext context, String value) =>
    ApOptions.label(value, context.isArabic);
