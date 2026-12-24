import 'input_config_model.dart';
import 'stepper_constants.dart';

List<OptionItem> getSubUnitOptions(String unitType) {
  if (unitType == 'chalet_inside') {
    return [
      const OptionItem(key: 'Apartments', value: 'apartments'),
      const OptionItem(key: 'Duplexes', value: 'duplexes'),
      const OptionItem(key: 'Studios', value: 'studios'),
      const OptionItem(key: 'Penthouses', value: 'penthouses'),
    ];
  }
  if (unitType == 'chalet') {
    return [
      const OptionItem(key: 'Apartments', value: 'apartments'),
      const OptionItem(key: 'Duplexes', value: 'duplexes'),
      const OptionItem(key: 'Studios', value: 'studios'),
      const OptionItem(key: 'Penthouses', value: 'penthouses'),
      const OptionItem(key: 'Basements', value: 'basements'),
      const OptionItem(key: 'Roofs', value: 'roofs'),
    ];
  }
  if (unitType == 'vacation_villas') {
    return [
      const OptionItem(key: 'Town Houses', value: 'town_houses'),
      const OptionItem(key: 'Twin Houses', value: 'twin_houses'),
      const OptionItem(key: 'Standalone Villas', value: 'standalone_villas'),
    ];
  }
  return [];
}

class PurchasingConfigService {
  final bool Function()? isClientCallback;
  final bool Function()? getInsideCompoundPrivilegeCallback;

  PurchasingConfigService({
    this.isClientCallback,
    this.getInsideCompoundPrivilegeCallback,
  });

  bool _isClient() => isClientCallback?.call() ?? false;
  bool _getInsideCompoundPrivilege() => getInsideCompoundPrivilegeCallback?.call() ?? true;

  List<InputConfig> _createLocationInputs() {
    return [
      InputConfig(
        step: 2,
        name: 'compoundName',
        type: InputFieldType.text,
        label: 'Compound Name',
        visibility: () => _getInsideCompoundPrivilege(),
      ),
      InputConfig(
        step: 2,
        name: 'locationSuggestions',
        type: InputFieldType.checkbox,
        label: 'Location Suggestions',
        visibility: () => _isClient(),
      ),
      InputConfig(
        step: 2,
        name: 'cityId',
        type: InputFieldType.select,
        label: 'City',
        options: const [],
      ),
      InputConfig(
        step: 2,
        name: 'areaId',
        type: InputFieldType.select,
        label: 'Area',
        options: const [],
      ),
      InputConfig(
        step: 2,
        name: 'subAreaId',
        type: InputFieldType.select,
        label: 'Sub Area',
        options: const [],
      ),
    ];
  }

  List<InputConfig> _createPurchaseLocationInputs() {
    return _createLocationInputs();
  }

  List<InputConfig> _createUnitInformationInputs(bool includeRooms) {
    final baseInputs = <InputConfig>[
      const InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
      ),
      const InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
      ),
      InputConfig(
        step: 3,
        name: 'areaSuggestions',
        type: InputFieldType.checkbox,
        label: 'Area Suggestions',
        visibility: () => _isClient(),
      ),
      InputConfig(
        step: 3,
        name: 'floor',
        type: InputFieldType.select,
        label: 'Floor',
        options: floorTypesOptions,
      ),
    ];

    if (includeRooms) {
      baseInputs.addAll([
        const InputConfig(
          step: 3,
          name: 'rooms',
          type: InputFieldType.number,
          label: 'Number of Rooms',
        ),
        const InputConfig(
          step: 3,
          name: 'bathRooms',
          type: InputFieldType.number,
          label: 'Number of Bathrooms',
        ),
      ]);
    }

    baseInputs.addAll([
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseSpecificFinishingStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: purchaseOtherAccessoriesOptions,
      ),
      const InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
      ),
    ]);

    return baseInputs;
  }

  List<InputConfig> _createCommercialUnitInformationInputs(bool includeFitOut) {
    final baseInputs = <InputConfig>[
      const InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
      ),
      const InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
      ),
      InputConfig(
        step: 3,
        name: 'areaSuggestions',
        type: InputFieldType.checkbox,
        label: 'Area Suggestions',
        visibility: () => _isClient(),
      ),
      InputConfig(
        step: 3,
        name: 'floor',
        type: InputFieldType.select,
        label: 'Floor',
        options: floorTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseSpecificFinishingStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
      ),
      const InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
      ),
      const InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
      ),
    ];

    if (includeFitOut) {
      baseInputs.add(
        InputConfig(
          step: 3,
          name: 'fitOutCondition',
          type: InputFieldType.select,
          label: 'Fitout Condition',
          options: fitOutConditionTypesOptions,
        ),
      );
    }

    baseInputs.addAll([
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: purchaseOtherAccessoriesOptions,
      ),
      const InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
      ),
    ]);

    return baseInputs;
  }

  List<InputConfig> _createPharmaciesUnitInformationInputs(bool includeFitOut) {
    final baseInputs = <InputConfig>[
      const InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
      ),
      const InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
      ),
      InputConfig(
        step: 3,
        name: 'areaSuggestions',
        type: InputFieldType.checkbox,
        label: 'Area Suggestions',
        visibility: () => _isClient(),
      ),
      InputConfig(
        step: 3,
        name: 'floor',
        type: InputFieldType.select,
        label: 'Floor',
        options: floorTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseSpecificFinishingStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
      ),
    ];

    if (includeFitOut) {
      baseInputs.add(
        InputConfig(
          step: 3,
          name: 'fitOutCondition',
          type: InputFieldType.select,
          label: 'Fitout Condition',
          options: fitOutConditionTypesOptions,
        ),
      );
    }

    baseInputs.addAll([
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: purchaseOtherAccessoriesOptions,
      ),
      const InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
      ),
    ]);

    return baseInputs;
  }

  List<InputConfig> _createShopUnitInformationInputs() {
    return [
      const InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
      ),
      const InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
      ),
      InputConfig(
        step: 3,
        name: 'areaSuggestions',
        type: InputFieldType.checkbox,
        label: 'Area Suggestions',
        visibility: () => _isClient(),
      ),
      InputConfig(
        step: 3,
        name: 'floor',
        type: InputFieldType.select,
        label: 'Floor',
        options: floorTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseSpecificFinishingStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
      ),
      const InputConfig(
        step: 3,
        name: 'shopActivity',
        type: InputFieldType.text,
        label: 'Activity',
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: purchaseOtherAccessoriesOptions,
      ),
      const InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
      ),
    ];
  }

  List<InputConfig> _createCommercialAdminBuildingUnitInformationInputs() {
    return [
      const InputConfig(
        step: 3,
        name: 'groundAreaMin',
        type: InputFieldType.number,
        label: 'Ground Area Min (m²)',
      ),
      const InputConfig(
        step: 3,
        name: 'groundAreaMax',
        type: InputFieldType.number,
        label: 'Ground Area Max (m²)',
      ),
      InputConfig(
        step: 3,
        name: 'areaSuggestions',
        type: InputFieldType.checkbox,
        label: 'Area Suggestions',
        visibility: () => _isClient(),
      ),
      const InputConfig(
        step: 3,
        name: 'buildingAreaMin',
        type: InputFieldType.number,
        label: 'Building Area Min (m²)',
      ),
      const InputConfig(
        step: 3,
        name: 'buildingAreaMax',
        type: InputFieldType.number,
        label: 'Building Area Max (m²)',
      ),
      InputConfig(
        step: 3,
        name: 'buildingAreaSuggestions',
        type: InputFieldType.checkbox,
        label: 'Building Area Suggestions',
        visibility: () => _isClient(),
      ),
      const InputConfig(
        step: 3,
        name: 'numberOfFloors',
        type: InputFieldType.number,
        label: 'Number of Floors',
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseSpecificFinishingStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'activity',
        type: InputFieldType.select,
        label: 'Activity Status',
        options: activityTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: purchaseOtherAccessoriesOptions,
      ),
      const InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
      ),
    ];
  }

  List<InputConfig> _createVacationVillasInformationInputs() {
    return [
      const InputConfig(
        step: 3,
        name: 'villageName',
        type: InputFieldType.text,
        label: 'Village Name',
      ),
      InputConfig(
        step: 3,
        name: 'subUnitType',
        type: InputFieldType.select,
        label: 'SubUnit Type',
        options: getSubUnitOptions('vacation_villas'),
      ),
      const InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
      ),
      const InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
      ),
      InputConfig(
        step: 3,
        name: 'areaSuggestions',
        type: InputFieldType.checkbox,
        label: 'Area Suggestions',
        visibility: () => _isClient(),
      ),
      const InputConfig(
        step: 3,
        name: 'numberOfFloors',
        type: InputFieldType.number,
        label: 'Number of Floors',
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: purchaseVacationUnitViewTypesOptions,
      ),
      const InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
      ),
      const InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseFinishingStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'furnishingStatus',
        type: InputFieldType.select,
        label: 'Furnishing Status',
        options: furnishingStatusOptions,
      ),
      const InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
      ),
    ];
  }

  List<InputConfig> _createChaletsInformationInputs(List<OptionItem>? subUnitOptions) {
    return [
      const InputConfig(
        step: 3,
        name: 'villageName',
        type: InputFieldType.text,
        label: 'Village Name',
      ),
      InputConfig(
        step: 3,
        name: 'subUnitType',
        type: InputFieldType.select,
        label: 'SubUnit Type',
        options: subUnitOptions ?? getSubUnitOptions('chalet'),
      ),
      const InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
      ),
      const InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
      ),
      InputConfig(
        step: 3,
        name: 'areaSuggestions',
        type: InputFieldType.checkbox,
        label: 'Area Suggestions',
        visibility: () => _isClient(),
      ),
      InputConfig(
        step: 3,
        name: 'floor',
        type: InputFieldType.select,
        label: 'Floor',
        options: floorTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: purchaseVacationUnitViewTypesOptions,
      ),
      const InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
      ),
      const InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseFinishingStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'furnishingStatus',
        type: InputFieldType.select,
        label: 'Furnishing Status',
        options: allFurnishingStatusOptions,
      ),
      const InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
      ),
    ];
  }

  List<InputConfig> _createPurchaseHouseUnitInformationInputs() {
    return [
      const InputConfig(
        step: 3,
        name: 'groundAreaMin',
        type: InputFieldType.number,
        label: 'Ground Area Min (m²)',
      ),
      const InputConfig(
        step: 3,
        name: 'groundAreaMax',
        type: InputFieldType.number,
        label: 'Ground Area Max (m²)',
      ),
      InputConfig(
        step: 3,
        name: 'areaSuggestions',
        type: InputFieldType.checkbox,
        label: 'Area Suggestions',
        visibility: () => _isClient(),
      ),
      const InputConfig(
        step: 3,
        name: 'buildingAreaMin',
        type: InputFieldType.number,
        label: 'Building Area Min (m²)',
      ),
      const InputConfig(
        step: 3,
        name: 'buildingAreaMax',
        type: InputFieldType.number,
        label: 'Building Area Max (m²)',
      ),
      InputConfig(
        step: 3,
        name: 'buildingAreaSuggestions',
        type: InputFieldType.checkbox,
        label: 'Building Area Suggestions',
        visibility: () => _isClient(),
      ),
      const InputConfig(
        step: 3,
        name: 'numberOfFloors',
        type: InputFieldType.number,
        label: 'Number of Floors',
      ),
      const InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
      ),
      const InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseFinishingStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: otherAccessoriesOptions,
      ),
      const InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
      ),
    ];
  }

  List<InputConfig> _createPenthouseUnitInformationInputs() {
    return [
      const InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
      ),
      const InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
      ),
      InputConfig(
        step: 3,
        name: 'areaSuggestions',
        type: InputFieldType.checkbox,
        label: 'Area Suggestions',
        visibility: () => _isClient(),
      ),
      const InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
      ),
      const InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseFinishingStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: otherAccessoriesOptions,
      ),
      const InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
      ),
    ];
  }

  List<InputConfig> _createVillaUnitInformationInputs() {
    return [
      const InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
      ),
      const InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
      ),
      InputConfig(
        step: 3,
        name: 'areaSuggestions',
        type: InputFieldType.checkbox,
        label: 'Area Suggestions',
        visibility: () => _isClient(),
      ),
      const InputConfig(
        step: 3,
        name: 'numberOfFloors',
        type: InputFieldType.number,
        label: 'Number of Floors',
      ),
      const InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
      ),
      const InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseFinishingStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: otherAccessoriesOptions,
      ),
      const InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
      ),
    ];
  }

  List<InputConfig> _createFinancialInputs() {
    return [
      const InputConfig(
        step: 5,
        name: 'averageUnitPriceMin',
        type: InputFieldType.number,
        label: 'Unit Price Min',
      ),
      const InputConfig(
        step: 5,
        name: 'averageUnitPriceMax',
        type: InputFieldType.number,
        label: 'Unit Price Max',
      ),
      InputConfig(
        step: 5,
        name: 'unitPriceSuggestions',
        type: InputFieldType.checkbox,
        label: 'Unit Price Suggestions',
        visibility: () => _isClient(),
      ),
      InputConfig(
        step: 5,
        name: 'paymentMethod',
        type: InputFieldType.select,
        label: 'Payment Methods',
        options: paymentMethodOptions,
      ),
    ];
  }

  // ==========================================================================
  // PURCHASING / RESALE INSIDE COMPOUND / APARTMENTS (شقة) — الحالة المعتمدة
  // نطاق التخصص: ريسيل داخل كمبوند — النوع: شراء — نوع الوحدة: شقة
  // الحقول والترتيب والإجبارية هنا متطابقة مع الحالة المعتمدة، ومعزولة في
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // الخطوات: 1 إعدادات الطلب، 2 الموقع، 3 بيانات الوحدة، 4 المعلومات المالية
  // (الشراء مفيهوش خطوة مستندات، فالخطوة المالية رقمها 4).
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة والمنطقة الفرعية (ومعاها «المنطقة الفرعية
  /// الأخرى» لما يختار «أخري») بيرسمهم الـ widget نفسه، وبعدهم اسم الكمبوند.
  List<InputConfig> _createResaleInsideCompoundPurchasingApartmentsLocationInputs() {
    return const [
      InputConfig(
        step: 2,
        name: 'compoundName',
        type: InputFieldType.text,
        label: 'Compound Name',
        requiredOverride: false,
      ),
      InputConfig(
        step: 2,
        name: 'cityId',
        type: InputFieldType.select,
        label: 'City',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'areaId',
        type: InputFieldType.select,
        label: 'Area',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'subAreaId',
        type: InputFieldType.select,
        label: 'Sub Area',
        requiredOverride: false,
      ),
    ];
  }

  /// خطوة 3 — بيانات الوحدة بالترتيب المعتمد.
  List<InputConfig> _createResaleInsideCompoundPurchasingApartmentsUnitInformationInputs() {
    return const [
      InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'floor',
        type: InputFieldType.select,
        label: 'Floor',
        options: floorTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseSpecificFinishingStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'الكماليات الاخري',
        options: primaryInsideCompoundOtherAccessoriesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
        requiredOverride: false,
      ),
    ];
  }

  /// الخطوة المالية — الحد الأدنى والأقصى لمتوسط سعر الوحدة (إجباري)
  /// ونظام السداد المطلوب (اختياري).
  List<InputConfig> _createResaleInsideCompoundPurchasingApartmentsFinancialInputs() {
    return const [
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMin',
        type: InputFieldType.number,
        label: 'Average Unit Price Min',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMax',
        type: InputFieldType.number,
        label: 'Average Unit Price Max',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'paymentMethod',
        type: InputFieldType.select,
        label: 'Payment Method',
        options: paymentMethodOptions,
        requiredOverride: false,
      ),
    ];
  }

  // ==========================================================================
  // PURCHASING / PRIMARY INSIDE COMPOUND / APARTMENTS (شقة) — الحالة المعتمدة
  // نطاق التخصص: برايمري داخل كمبوند — النوع: شراء — نوع الوحدة: شقة
  // الحقول والترتيب والإجبارية هنا متطابقة مع الحالة المعتمدة، ومعزولة في
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // الخطوات: 1 إعدادات الطلب، 2 الموقع، 3 بيانات الوحدة، 4 المعلومات المالية
  // (الشراء مفيهوش خطوة مستندات، فالخطوة المالية رقمها 4).
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة والمنطقة الفرعية (ومعاها «المنطقة الفرعية
  /// الأخرى» لما يختار «أخري») بيرسمهم الـ widget نفسه، وبعدهم اسم الكمبوند.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingApartmentsLocationInputs() {
    return const [
      InputConfig(
        step: 2,
        name: 'compoundName',
        type: InputFieldType.text,
        label: 'Compound Name',
        requiredOverride: false,
      ),
      InputConfig(
        step: 2,
        name: 'cityId',
        type: InputFieldType.select,
        label: 'City',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'areaId',
        type: InputFieldType.select,
        label: 'Area',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'subAreaId',
        type: InputFieldType.select,
        label: 'Sub Area',
        requiredOverride: false,
      ),
    ];
  }

  /// خطوة 3 — بيانات الوحدة بالترتيب المعتمد.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingApartmentsUnitInformationInputs() {
    return const [
      InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'floor',
        type: InputFieldType.select,
        label: 'Floor',
        options: floorTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseSpecificFinishingStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'الكماليات الاخري',
        options: primaryInsideCompoundOtherAccessoriesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
        requiredOverride: false,
      ),
    ];
  }

  /// الخطوة المالية — الحد الأدنى والأقصى لمتوسط سعر الوحدة (إجباري)
  /// ونظام السداد المطلوب (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingApartmentsFinancialInputs() {
    return const [
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMin',
        type: InputFieldType.number,
        label: 'Average Unit Price Min',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMax',
        type: InputFieldType.number,
        label: 'Average Unit Price Max',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'paymentMethod',
        type: InputFieldType.select,
        label: 'Payment Method',
        options: paymentMethodOptions,
        requiredOverride: false,
      ),
    ];
  }

  // ==========================================================================
  // برايمري داخل كمبوند / شراء / ستاند الون فيلا
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (ومعاها «أخري»)
  /// بيرسمهم الـ widget نفسه، وبعدهم اسم الكمبوند.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingStandaloneVillasLocationInputs() {
    return _createPrimaryInsideCompoundPurchasingApartmentsLocationInputs();
  }

  /// خطوة 3 — بيانات الوحدة بالترتيب المعتمد.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingStandaloneVillasUnitInformationInputs() {
    return const [
      InputConfig(
        step: 3,
        name: 'groundAreaMin',
        type: InputFieldType.number,
        label: 'Ground Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'groundAreaMax',
        type: InputFieldType.number,
        label: 'Ground Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'buildingAreaMin',
        type: InputFieldType.number,
        label: 'Building Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'buildingAreaMax',
        type: InputFieldType.number,
        label: 'Building Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'numberOfFloors',
        type: InputFieldType.number,
        label: 'Number of Floors',
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseFinishingStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: otherAccessoriesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
        requiredOverride: false,
      ),
    ];
  }

  /// الخطوة المالية — الحد الأدنى والأقصى لمتوسط سعر الوحدة (إجباري)
  /// ونظام السداد المطلوب (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingStandaloneVillasFinancialInputs() {
    return _createPrimaryInsideCompoundPurchasingApartmentsFinancialInputs();
  }

  // ==========================================================================
  // برايمري داخل كمبوند / شراء / عيادة طبية
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (ومعاها «أخري»)
  /// بيرسمهم الـ widget نفسه، وبعدهم اسم الكمبوند (إجباري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingMedicalClinicsLocationInputs() {
    return const [
      InputConfig(
        step: 2,
        name: 'cityId',
        type: InputFieldType.select,
        label: 'City',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'areaId',
        type: InputFieldType.select,
        label: 'Area',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'subAreaId',
        type: InputFieldType.select,
        label: 'Sub Area',
        requiredOverride: false,
      ),
      InputConfig(
        step: 2,
        name: 'compoundName',
        type: InputFieldType.text,
        label: 'Compound Name',
        requiredOverride: true,
      ),
    ];
  }

  /// خطوة 3 — بيانات الوحدة بالترتيب المعتمد.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingMedicalClinicsUnitInformationInputs() {
    return const [
      InputConfig(
        step: 3,
        name: 'groundAreaMin',
        type: InputFieldType.number,
        label: 'Ground Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'groundAreaMax',
        type: InputFieldType.number,
        label: 'Ground Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'floor',
        type: InputFieldType.select,
        label: 'Floor',
        options: floorTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseSpecificFinishingStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'الكماليات الاخري',
        options: primaryInsideCompoundOtherAccessoriesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
        requiredOverride: false,
      ),
    ];
  }

  /// الخطوة المالية — الحد الأدنى والأقصى لمتوسط سعر الوحدة
  /// ونظام السداد المطلوب، والتلاتة إجباريين.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingMedicalClinicsFinancialInputs() {
    return const [
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMin',
        type: InputFieldType.number,
        label: 'Average Unit Price Min',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMax',
        type: InputFieldType.number,
        label: 'Average Unit Price Max',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'paymentMethod',
        type: InputFieldType.select,
        label: 'Payment Method',
        options: paymentMethodOptions,
        requiredOverride: true,
      ),
    ];
  }

  // ==========================================================================
  // برايمري داخل كمبوند / شراء / مبنى إداري تجاري
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (ومعاها «أخري»)
  /// بيرسمهم الـ widget نفسه، وبعدهم اسم الكمبوند (إجباري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingCommercialAdminBuildingsLocationInputs() {
    return const [
      InputConfig(
        step: 2,
        name: 'cityId',
        type: InputFieldType.select,
        label: 'City',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'areaId',
        type: InputFieldType.select,
        label: 'Area',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'subAreaId',
        type: InputFieldType.select,
        label: 'Sub Area',
        requiredOverride: false,
      ),
      InputConfig(
        step: 2,
        name: 'compoundName',
        type: InputFieldType.text,
        label: 'Compound Name',
        requiredOverride: true,
      ),
    ];
  }

  /// خطوة 3 — بيانات الوحدة بالترتيب المعتمد.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingCommercialAdminBuildingsUnitInformationInputs() {
    return const [
      InputConfig(
        step: 3,
        name: 'groundAreaMin',
        type: InputFieldType.number,
        label: 'Ground Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'groundAreaMax',
        type: InputFieldType.number,
        label: 'Ground Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'buildingAreaMin',
        type: InputFieldType.number,
        label: 'Building Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'buildingAreaMax',
        type: InputFieldType.number,
        label: 'Building Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'numberOfFloors',
        type: InputFieldType.number,
        label: 'Number of Floors',
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseSpecificFinishingStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'activity',
        type: InputFieldType.select,
        label: 'Activity Status',
        options: activityTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: purchaseOtherAccessoriesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
        requiredOverride: false,
      ),
    ];
  }

  /// الخطوة المالية — الحد الأدنى والأقصى لمتوسط سعر الوحدة
  /// ونظام السداد المطلوب، والتلاتة إجباريين.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingCommercialAdminBuildingsFinancialInputs() {
    return const [
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMin',
        type: InputFieldType.number,
        label: 'Average Unit Price Min',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMax',
        type: InputFieldType.number,
        label: 'Average Unit Price Max',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'paymentMethod',
        type: InputFieldType.select,
        label: 'Payment Method',
        options: paymentMethodOptions,
        requiredOverride: true,
      ),
    ];
  }

  // ==========================================================================
  // برايمري داخل كمبوند / شراء / اي فيلا
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (ومعاها «أخري»)
  /// بيرسمهم الـ widget نفسه، وبعدهم اسم الكمبوند (إجباري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingIVillaLocationInputs() {
    return const [
      InputConfig(
        step: 2,
        name: 'cityId',
        type: InputFieldType.select,
        label: 'City',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'areaId',
        type: InputFieldType.select,
        label: 'Area',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'subAreaId',
        type: InputFieldType.select,
        label: 'Sub Area',
        requiredOverride: false,
      ),
      InputConfig(
        step: 2,
        name: 'compoundName',
        type: InputFieldType.text,
        label: 'Compound Name',
        requiredOverride: true,
      ),
    ];
  }

  /// خطوة 3 — بيانات الوحدة بالترتيب المعتمد.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingIVillaUnitInformationInputs() {
    return const [
      InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'numberOfFloors',
        type: InputFieldType.number,
        label: 'Number of Floors',
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseFinishingStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: otherAccessoriesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
        requiredOverride: false,
      ),
    ];
  }

  /// الخطوة المالية — الحد الأدنى والأقصى لمتوسط سعر الوحدة
  /// ونظام السداد المطلوب، والتلاتة إجباريين.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingIVillaFinancialInputs() {
    return const [
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMin',
        type: InputFieldType.number,
        label: 'Average Unit Price Min',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMax',
        type: InputFieldType.number,
        label: 'Average Unit Price Max',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'paymentMethod',
        type: InputFieldType.select,
        label: 'Payment Method',
        options: paymentMethodOptions,
        requiredOverride: true,
      ),
    ];
  }

  // ==========================================================================
  // برايمري داخل كمبوند / شراء / دوبلكس
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (ومعاها «أخري»)
  /// بيرسمهم الـ widget نفسه، وبعدهم اسم الكمبوند (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingDuplexesLocationInputs() {
    return const [
      InputConfig(
        step: 2,
        name: 'cityId',
        type: InputFieldType.select,
        label: 'City',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'areaId',
        type: InputFieldType.select,
        label: 'Area',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'subAreaId',
        type: InputFieldType.select,
        label: 'Sub Area',
        requiredOverride: false,
      ),
      InputConfig(
        step: 2,
        name: 'compoundName',
        type: InputFieldType.text,
        label: 'Compound Name',
        requiredOverride: false,
      ),
    ];
  }

  /// خطوة 3 — بيانات الوحدة بالترتيب المعتمد.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingDuplexesUnitInformationInputs() {
    return const [
      InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'floor',
        type: InputFieldType.select,
        label: 'Floor',
        options: floorTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseSpecificFinishingStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'الكماليات الاخري',
        options: primaryInsideCompoundOtherAccessoriesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
        requiredOverride: false,
      ),
    ];
  }

  /// الخطوة المالية — الحد الأدنى والأقصى لمتوسط سعر الوحدة (إجباري)
  /// ونظام السداد المطلوب (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingDuplexesFinancialInputs() {
    return const [
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMin',
        type: InputFieldType.number,
        label: 'Average Unit Price Min',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMax',
        type: InputFieldType.number,
        label: 'Average Unit Price Max',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'paymentMethod',
        type: InputFieldType.select,
        label: 'Payment Method',
        options: paymentMethodOptions,
        requiredOverride: false,
      ),
    ];
  }

  // ==========================================================================
  // برايمري داخل كمبوند / شراء / بنت هاوس
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (ومعاها «أخري»)
  /// بيرسمهم الـ widget نفسه، وبعدهم اسم الكمبوند (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingPenthousesLocationInputs() {
    return const [
      InputConfig(
        step: 2,
        name: 'cityId',
        type: InputFieldType.select,
        label: 'City',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'areaId',
        type: InputFieldType.select,
        label: 'Area',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'subAreaId',
        type: InputFieldType.select,
        label: 'Sub Area',
        requiredOverride: false,
      ),
      InputConfig(
        step: 2,
        name: 'compoundName',
        type: InputFieldType.text,
        label: 'Compound Name',
        requiredOverride: false,
      ),
    ];
  }

  /// خطوة 3 — بيانات الوحدة بالترتيب المعتمد.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingPenthousesUnitInformationInputs() {
    return const [
      InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'floor',
        type: InputFieldType.select,
        label: 'Floor',
        options: floorTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseFinishingStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: otherAccessoriesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
        requiredOverride: false,
      ),
    ];
  }

  /// الخطوة المالية — الحد الأدنى والأقصى لمتوسط سعر الوحدة (إجباري)
  /// ونظام السداد المطلوب (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingPenthousesFinancialInputs() {
    return const [
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMin',
        type: InputFieldType.number,
        label: 'Average Unit Price Min',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMax',
        type: InputFieldType.number,
        label: 'Average Unit Price Max',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'paymentMethod',
        type: InputFieldType.select,
        label: 'Payment Method',
        options: paymentMethodOptions,
        requiredOverride: false,
      ),
    ];
  }

  // ==========================================================================
  // برايمري داخل كمبوند / شراء / صيدلية
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (ومعاها «أخري»)
  /// بيرسمهم الـ widget نفسه، وبعدهم اسم الكمبوند (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingPharmaciesLocationInputs() {
    return const [
      InputConfig(
        step: 2,
        name: 'cityId',
        type: InputFieldType.select,
        label: 'City',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'areaId',
        type: InputFieldType.select,
        label: 'Area',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'subAreaId',
        type: InputFieldType.select,
        label: 'Sub Area',
        requiredOverride: false,
      ),
      InputConfig(
        step: 2,
        name: 'compoundName',
        type: InputFieldType.text,
        label: 'Compound Name',
        requiredOverride: false,
      ),
    ];
  }

  /// خطوة 3 — بيانات الوحدة بالترتيب المعتمد.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingPharmaciesUnitInformationInputs() {
    return const [
      InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'floor',
        type: InputFieldType.select,
        label: 'Floor',
        options: floorTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseSpecificFinishingStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'fitOutCondition',
        type: InputFieldType.select,
        label: 'Fitout Condition',
        options: fitOutConditionTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: purchaseOtherAccessoriesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
        requiredOverride: false,
      ),
    ];
  }

  /// الخطوة المالية — الحد الأدنى والأقصى لمتوسط سعر الوحدة (إجباري)
  /// ونظام السداد المطلوب (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingPharmaciesFinancialInputs() {
    return const [
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMin',
        type: InputFieldType.number,
        label: 'Average Unit Price Min',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMax',
        type: InputFieldType.number,
        label: 'Average Unit Price Max',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'paymentMethod',
        type: InputFieldType.select,
        label: 'Payment Method',
        options: paymentMethodOptions,
        requiredOverride: false,
      ),
    ];
  }

  // ==========================================================================
  // برايمري داخل كمبوند / شراء / شاليه مصيفي
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (ومعاها «أخري»)
  /// بيرسمهم الـ widget نفسه، وبعدهم اسم الكمبوند (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingChaletsLocationInputs() {
    return const [
      InputConfig(
        step: 2,
        name: 'cityId',
        type: InputFieldType.select,
        label: 'City',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'areaId',
        type: InputFieldType.select,
        label: 'Area',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'subAreaId',
        type: InputFieldType.select,
        label: 'Sub Area',
        requiredOverride: false,
      ),
      InputConfig(
        step: 2,
        name: 'compoundName',
        type: InputFieldType.text,
        label: 'Compound Name',
        requiredOverride: false,
      ),
    ];
  }

  /// خطوة 3 — بيانات الوحدة بالترتيب المعتمد.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingChaletsUnitInformationInputs() {
    return [
      const InputConfig(
        step: 3,
        name: 'villageName',
        type: InputFieldType.text,
        label: 'Village Name',
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'subUnitType',
        type: InputFieldType.select,
        label: 'SubUnit Type',
        options: getSubUnitOptions('chalet'),
        requiredOverride: true,
      ),
      const InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
        requiredOverride: true,
      ),
      const InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
        requiredOverride: true,
      ),
      const InputConfig(
        step: 3,
        name: 'floor',
        type: InputFieldType.select,
        label: 'Floor',
        options: floorTypesOptions,
        requiredOverride: true,
      ),
      const InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: purchaseVacationUnitViewTypesOptions,
        requiredOverride: false,
      ),
      const InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
        requiredOverride: true,
      ),
      const InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
        requiredOverride: true,
      ),
      const InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseFinishingStatusTypesOptions,
        requiredOverride: true,
      ),
      const InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
        requiredOverride: true,
      ),
      const InputConfig(
        step: 3,
        name: 'furnishingStatus',
        type: InputFieldType.select,
        label: 'Furnishing Status',
        options: allFurnishingStatusOptions,
        requiredOverride: true,
      ),
      const InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: otherAccessoriesOptions,
        requiredOverride: false,
      ),
      const InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
        requiredOverride: false,
      ),
    ];
  }

  /// الخطوة المالية — الحد الأدنى والأقصى لمتوسط سعر الوحدة (إجباري)
  /// ونظام السداد المطلوب (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingChaletsFinancialInputs() {
    return const [
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMin',
        type: InputFieldType.number,
        label: 'Average Unit Price Min',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMax',
        type: InputFieldType.number,
        label: 'Average Unit Price Max',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'paymentMethod',
        type: InputFieldType.select,
        label: 'Payment Method',
        options: paymentMethodOptions,
        requiredOverride: false,
      ),
    ];
  }

  // ==========================================================================
  // برايمري داخل كمبوند / شراء / تاون هاوس
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (ومعاها «أخري»)
  /// بيرسمهم الـ widget نفسه، وبعدهم اسم الكمبوند (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingTownHousesLocationInputs() {
    return const [
      InputConfig(
        step: 2,
        name: 'cityId',
        type: InputFieldType.select,
        label: 'City',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'areaId',
        type: InputFieldType.select,
        label: 'Area',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'subAreaId',
        type: InputFieldType.select,
        label: 'Sub Area',
        requiredOverride: false,
      ),
      InputConfig(
        step: 2,
        name: 'compoundName',
        type: InputFieldType.text,
        label: 'Compound Name',
        requiredOverride: false,
      ),
    ];
  }

  /// خطوة 3 — بيانات الوحدة بالترتيب المعتمد.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingTownHousesUnitInformationInputs() {
    return const [
      InputConfig(
        step: 3,
        name: 'groundAreaMin',
        type: InputFieldType.number,
        label: 'Ground Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'groundAreaMax',
        type: InputFieldType.number,
        label: 'Ground Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'buildingAreaMin',
        type: InputFieldType.number,
        label: 'Building Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'buildingAreaMax',
        type: InputFieldType.number,
        label: 'Building Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'numberOfFloors',
        type: InputFieldType.number,
        label: 'Number of Floors',
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'rooms',
        type: InputFieldType.number,
        label: 'Number of Rooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'bathRooms',
        type: InputFieldType.number,
        label: 'Number of Bathrooms',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseFinishingStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: otherAccessoriesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
        requiredOverride: false,
      ),
    ];
  }

  /// الخطوة المالية — الحد الأدنى والأقصى لمتوسط سعر الوحدة (إجباري)
  /// ونظام السداد المطلوب (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingTownHousesFinancialInputs() {
    return const [
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMin',
        type: InputFieldType.number,
        label: 'Average Unit Price Min',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMax',
        type: InputFieldType.number,
        label: 'Average Unit Price Max',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'paymentMethod',
        type: InputFieldType.select,
        label: 'Payment Method',
        options: paymentMethodOptions,
        requiredOverride: false,
      ),
    ];
  }

  // ==========================================================================
  // برايمري داخل كمبوند / شراء / محل تجاري
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (ومعاها «أخري»)
  /// بيرسمهم الـ widget نفسه، وبعدهم اسم الكمبوند (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingCommercialStoresLocationInputs() {
    return const [
      InputConfig(
        step: 2,
        name: 'cityId',
        type: InputFieldType.select,
        label: 'City',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'areaId',
        type: InputFieldType.select,
        label: 'Area',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'subAreaId',
        type: InputFieldType.select,
        label: 'Sub Area',
        requiredOverride: false,
      ),
      InputConfig(
        step: 2,
        name: 'compoundName',
        type: InputFieldType.text,
        label: 'Compound Name',
        requiredOverride: false,
      ),
    ];
  }

  /// خطوة 3 — بيانات الوحدة بالترتيب المعتمد.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingCommercialStoresUnitInformationInputs() {
    return const [
      InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'floor',
        type: InputFieldType.select,
        label: 'Floor',
        options: floorTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseSpecificFinishingStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'shopActivity',
        type: InputFieldType.text,
        label: 'Activity',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'Other Accessories',
        options: purchaseOtherAccessoriesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
        requiredOverride: false,
      ),
    ];
  }

  /// الخطوة المالية — الحد الأدنى والأقصى لمتوسط سعر الوحدة (إجباري)
  /// ونظام السداد المطلوب (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingCommercialStoresFinancialInputs() {
    return const [
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMin',
        type: InputFieldType.number,
        label: 'Average Unit Price Min',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMax',
        type: InputFieldType.number,
        label: 'Average Unit Price Max',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'paymentMethod',
        type: InputFieldType.select,
        label: 'Payment Method',
        options: paymentMethodOptions,
        requiredOverride: false,
      ),
    ];
  }

  // ==========================================================================
  // برايمري داخل كمبوند / شراء / ستديو
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (ومعاها «أخري»)
  /// بيرسمهم الـ widget نفسه، وبعدهم اسم الكمبوند (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingStudiosLocationInputs() {
    return const [
      InputConfig(
        step: 2,
        name: 'cityId',
        type: InputFieldType.select,
        label: 'City',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'areaId',
        type: InputFieldType.select,
        label: 'Area',
        requiredOverride: true,
      ),
      InputConfig(
        step: 2,
        name: 'subAreaId',
        type: InputFieldType.select,
        label: 'Sub Area',
        requiredOverride: false,
      ),
      InputConfig(
        step: 2,
        name: 'compoundName',
        type: InputFieldType.text,
        label: 'Compound Name',
        requiredOverride: false,
      ),
    ];
  }

  /// خطوة 3 — بيانات الوحدة بالترتيب المعتمد.
  List<InputConfig> _createPrimaryInsideCompoundPurchasingStudiosUnitInformationInputs() {
    return const [
      InputConfig(
        step: 3,
        name: 'unitAreaMin',
        type: InputFieldType.number,
        label: 'Unit Area Min (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitAreaMax',
        type: InputFieldType.number,
        label: 'Unit Area Max (m²)',
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'floor',
        type: InputFieldType.select,
        label: 'Floor',
        options: floorTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'unitView',
        type: InputFieldType.select,
        label: 'View',
        options: specificRentalUnitViewTypesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'finishingStatus',
        type: InputFieldType.select,
        label: 'Finishing Status',
        options: purchaseSpecificFinishingStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'deliveryStatus',
        type: InputFieldType.select,
        label: 'Delivery Status',
        options: purchaseDeliveryStatusTypesOptions,
        requiredOverride: true,
      ),
      InputConfig(
        step: 3,
        name: 'otherAccessories',
        type: InputFieldType.multiSelect,
        label: 'الكماليات الاخري',
        options: primaryInsideCompoundOtherAccessoriesOptions,
        requiredOverride: false,
      ),
      InputConfig(
        step: 3,
        name: 'notes',
        type: InputFieldType.textarea,
        label: 'Notes',
        requiredOverride: false,
      ),
    ];
  }

  /// الخطوة المالية — الحد الأدنى والأقصى لمتوسط سعر الوحدة (إجباري)
  /// ونظام السداد المطلوب (اختياري).
  List<InputConfig> _createPrimaryInsideCompoundPurchasingStudiosFinancialInputs() {
    return const [
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMin',
        type: InputFieldType.number,
        label: 'Average Unit Price Min',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'averageUnitPriceMax',
        type: InputFieldType.number,
        label: 'Average Unit Price Max',
        requiredOverride: true,
      ),
      InputConfig(
        step: 4,
        name: 'paymentMethod',
        type: InputFieldType.select,
        label: 'Payment Method',
        options: paymentMethodOptions,
        requiredOverride: false,
      ),
    ];
  }

  List<OptionItem> _createResaleInsideCompoundPurchasingChaletsSubUnitOptions() {
    final allOptions = getSubUnitOptions('chalet');
    return allOptions.where((option) => option.value != 'basements' && option.value != 'roofs').toList();
  }

  List<StepperConfiguration> getInputConfigs() {
    return [
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_apartments',
        inputs: [
          ..._createPrimaryInsideCompoundPurchasingApartmentsLocationInputs(),
          ..._createPrimaryInsideCompoundPurchasingApartmentsUnitInformationInputs(),
          ..._createPrimaryInsideCompoundPurchasingApartmentsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_duplexes',
        inputs: [
          ..._createPrimaryInsideCompoundPurchasingDuplexesLocationInputs(),
          ..._createPrimaryInsideCompoundPurchasingDuplexesUnitInformationInputs(),
          ..._createPrimaryInsideCompoundPurchasingDuplexesFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_studios',
        inputs: [
          ..._createPrimaryInsideCompoundPurchasingStudiosLocationInputs(),
          ..._createPrimaryInsideCompoundPurchasingStudiosUnitInformationInputs(),
          ..._createPrimaryInsideCompoundPurchasingStudiosFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_penthouses',
        inputs: [
          ..._createPrimaryInsideCompoundPurchasingPenthousesLocationInputs(),
          ..._createPrimaryInsideCompoundPurchasingPenthousesUnitInformationInputs(),
          ..._createPrimaryInsideCompoundPurchasingPenthousesFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_i_villa',
        inputs: [
          ..._createPrimaryInsideCompoundPurchasingIVillaLocationInputs(),
          ..._createPrimaryInsideCompoundPurchasingIVillaUnitInformationInputs(),
          ..._createPrimaryInsideCompoundPurchasingIVillaFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_twin_houses',
        inputs: [
          ..._createLocationInputs(),
          ..._createPurchaseHouseUnitInformationInputs(),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_town_houses',
        inputs: [
          ..._createPrimaryInsideCompoundPurchasingTownHousesLocationInputs(),
          ..._createPrimaryInsideCompoundPurchasingTownHousesUnitInformationInputs(),
          ..._createPrimaryInsideCompoundPurchasingTownHousesFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_standalone_villas',
        inputs: [
          ..._createPrimaryInsideCompoundPurchasingStandaloneVillasLocationInputs(),
          ..._createPrimaryInsideCompoundPurchasingStandaloneVillasUnitInformationInputs(),
          ..._createPrimaryInsideCompoundPurchasingStandaloneVillasFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_administrative_units',
        inputs: [
          ..._createLocationInputs(),
          ..._createCommercialUnitInformationInputs(false),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_medical_clinics',
        inputs: [
          ..._createPrimaryInsideCompoundPurchasingMedicalClinicsLocationInputs(),
          ..._createPrimaryInsideCompoundPurchasingMedicalClinicsUnitInformationInputs(),
          ..._createPrimaryInsideCompoundPurchasingMedicalClinicsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_pharmacies',
        inputs: [
          ..._createPrimaryInsideCompoundPurchasingPharmaciesLocationInputs(),
          ..._createPrimaryInsideCompoundPurchasingPharmaciesUnitInformationInputs(),
          ..._createPrimaryInsideCompoundPurchasingPharmaciesFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_commercial_stores',
        inputs: [
          ..._createPrimaryInsideCompoundPurchasingCommercialStoresLocationInputs(),
          ..._createPrimaryInsideCompoundPurchasingCommercialStoresUnitInformationInputs(),
          ..._createPrimaryInsideCompoundPurchasingCommercialStoresFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_commercial_administrative_buildings',
        inputs: [
          ..._createPrimaryInsideCompoundPurchasingCommercialAdminBuildingsLocationInputs(),
          ..._createPrimaryInsideCompoundPurchasingCommercialAdminBuildingsUnitInformationInputs(),
          ..._createPrimaryInsideCompoundPurchasingCommercialAdminBuildingsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_vacation_villa',
        inputs: [
          ..._createLocationInputs(),
          ..._createVacationVillasInformationInputs(),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'primary_inside_compound_purchasing_chalets',
        inputs: [
          ..._createPrimaryInsideCompoundPurchasingChaletsLocationInputs(),
          ..._createPrimaryInsideCompoundPurchasingChaletsUnitInformationInputs(),
          ..._createPrimaryInsideCompoundPurchasingChaletsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_apartments',
        inputs: [
          ..._createResaleInsideCompoundPurchasingApartmentsLocationInputs(),
          ..._createResaleInsideCompoundPurchasingApartmentsUnitInformationInputs(),
          ..._createResaleInsideCompoundPurchasingApartmentsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_duplexes',
        inputs: [
          ..._createLocationInputs(),
          ..._createUnitInformationInputs(true),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_studios',
        inputs: [
          ..._createLocationInputs(),
          ..._createUnitInformationInputs(false),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_penthouses',
        inputs: [
          ..._createLocationInputs(),
          ..._createPenthouseUnitInformationInputs(),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_i_villa',
        inputs: [
          ..._createLocationInputs(),
          ..._createVillaUnitInformationInputs(),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_twin_houses',
        inputs: [
          ..._createLocationInputs(),
          ..._createPurchaseHouseUnitInformationInputs(),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_town_houses',
        inputs: [
          ..._createLocationInputs(),
          ..._createPurchaseHouseUnitInformationInputs(),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_standalone_villas',
        inputs: [
          ..._createLocationInputs(),
          ..._createPurchaseHouseUnitInformationInputs(),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_administrative_units',
        inputs: [
          ..._createLocationInputs(),
          ..._createCommercialUnitInformationInputs(false),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_medical_clinics',
        inputs: [
          ..._createLocationInputs(),
          ..._createCommercialUnitInformationInputs(false),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_pharmacies',
        inputs: [
          ..._createLocationInputs(),
          ..._createPharmaciesUnitInformationInputs(false),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_commercial_stores',
        inputs: [
          ..._createLocationInputs(),
          ..._createShopUnitInformationInputs(),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_commercial_administrative_buildings',
        inputs: [
          ..._createLocationInputs(),
          ..._createCommercialAdminBuildingUnitInformationInputs(),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_vacation_villa',
        inputs: [
          ..._createLocationInputs(),
          ..._createVacationVillasInformationInputs(),
          ..._createFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'resale_inside_compound_purchasing_chalets',
        inputs: [
          ..._createLocationInputs(),
          ..._createChaletsInformationInputs(_createResaleInsideCompoundPurchasingChaletsSubUnitOptions()),
          ..._createFinancialInputs(),
        ],
      ),
    ];
  }

  List<String> getConfigurationKeys() {
    return [
      'primary_inside_compound_purchasing_apartments',
      'primary_inside_compound_purchasing_duplexes',
      'primary_inside_compound_purchasing_studios',
      'primary_inside_compound_purchasing_penthouses',
      'primary_inside_compound_purchasing_i_villa',
      'primary_inside_compound_purchasing_twin_houses',
      'primary_inside_compound_purchasing_town_houses',
      'primary_inside_compound_purchasing_standalone_villas',
      'primary_inside_compound_purchasing_administrative_units',
      'primary_inside_compound_purchasing_medical_clinics',
      'primary_inside_compound_purchasing_pharmacies',
      'primary_inside_compound_purchasing_commercial_stores',
      'primary_inside_compound_purchasing_commercial_administrative_buildings',
      'primary_inside_compound_purchasing_vacation_villa',
      'primary_inside_compound_purchasing_chalets',
      'resale_inside_compound_purchasing_apartments',
      'resale_inside_compound_purchasing_duplexes',
      'resale_inside_compound_purchasing_studios',
      'resale_inside_compound_purchasing_penthouses',
      'resale_inside_compound_purchasing_i_villa',
      'resale_inside_compound_purchasing_twin_houses',
      'resale_inside_compound_purchasing_town_houses',
      'resale_inside_compound_purchasing_standalone_villas',
      'resale_inside_compound_purchasing_administrative_units',
      'resale_inside_compound_purchasing_medical_clinics',
      'resale_inside_compound_purchasing_pharmacies',
      'resale_inside_compound_purchasing_commercial_stores',
      'resale_inside_compound_purchasing_commercial_administrative_buildings',
      'resale_inside_compound_purchasing_vacation_villa',
      'resale_inside_compound_purchasing_chalets',
    ];
  }
}
