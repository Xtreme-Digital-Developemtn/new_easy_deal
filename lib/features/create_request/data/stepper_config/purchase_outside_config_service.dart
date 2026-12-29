import 'input_config_model.dart';
import 'purchasing_config_service.dart' show getSubUnitOptions;
import 'stepper_constants.dart';

class PurchaseOutsideCompoundConfigService {
  List<StepperConfiguration> getInputConfigs() {
    return [
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_apartments',
        inputs: [
          ..._createPurchaseOutsideCompoundApartmentsLocationInputs(),
          ..._createPurchaseOutsideCompoundApartmentsUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundApartmentsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_duplexes',
        inputs: [
          ..._createPurchaseOutsideCompoundDuplexesLocationInputs(),
          ..._createPurchaseOutsideCompoundDuplexesUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundDuplexesFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_studios',
        inputs: [
          ..._createPurchaseOutsideCompoundStudiosLocationInputs(),
          ..._createPurchaseOutsideCompoundStudiosUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundStudiosFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_penthouses',
        inputs: [
          ..._createPurchaseOutsideCompoundPenthousesLocationInputs(),
          ..._createPurchaseOutsideCompoundPenthousesUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundPenthousesFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_basements',
        inputs: [
          ..._createPurchaseOutsideCompoundBasementsLocationInputs(),
          ..._createPurchaseOutsideCompoundBasementsUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundBasementsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_roofs',
        inputs: [
          ..._createPurchaseOutsideCompoundRoofsLocationInputs(),
          ..._createPurchaseOutsideCompoundRoofsUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundRoofsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_villas',
        inputs: [
          ..._createPurchaseOutsideCompoundVillasLocationInputs(),
          ..._createPurchaseOutsideCompoundVillasUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundVillasFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_administrative_units',
        inputs: [
          ..._createPurchaseOutsideCompoundAdministrativeUnitsLocationInputs(),
          ..._createPurchaseOutsideCompoundAdministrativeUnitsUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundAdministrativeUnitsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_medical_clinics',
        inputs: [
          ..._createPurchaseOutsideCompoundMedicalClinicsLocationInputs(),
          ..._createPurchaseOutsideCompoundMedicalClinicsUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundMedicalClinicsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_pharmacies',
        inputs: [
          ..._createPurchaseOutsideCompoundPharmaciesLocationInputs(),
          ..._createPurchaseOutsideCompoundPharmaciesUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundPharmaciesFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_commercial_stores',
        inputs: [
          ..._createPurchaseOutsideCompoundCommercialStoresLocationInputs(),
          ..._createPurchaseOutsideCompoundCommercialStoresUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundCommercialStoresFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_factory_lands',
        inputs: [
          ..._createPurchaseOutsideCompoundFactoryLandsLocationInputs(),
          ..._createPurchaseOutsideCompoundFactoryLandsUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundFactoryLandsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_warehouse_lands',
        inputs: [
          ..._createPurchaseOutsideCompoundWarehouseLandsLocationInputs(),
          ..._createPurchaseOutsideCompoundWarehouseLandsUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundWarehouseLandsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_residential_buildings',
        inputs: [
          ..._createPurchaseOutsideCompoundResidentialBuildingsLocationInputs(),
          ..._createPurchaseOutsideCompoundResidentialBuildingsUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundResidentialBuildingsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_residential_lands',
        inputs: [
          ..._createPurchaseOutsideCompoundResidentialLandsLocationInputs(),
          ..._createPurchaseOutsideCompoundResidentialLandsUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundResidentialLandsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_commercial_administrative_buildings',
        inputs: [
          ..._createPurchaseOutsideCompoundCommercialAdministrativeBuildingsLocationInputs(),
          ..._createPurchaseOutsideCompoundCommercialAdministrativeBuildingsUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundCommercialAdministrativeBuildingsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_commercial_administrative_lands',
        inputs: [
          ..._createPurchaseOutsideCompoundCommercialAdministrativeLandsLocationInputs(),
          ..._createPurchaseOutsideCompoundCommercialAdministrativeLandsUnitInformationInputs(),
          ..._createPurchaseOutsideCompoundCommercialAdministrativeLandsFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_vacation_villa',
        inputs: [
          ..._createPurchaseOutsideCompoundVacationVillasLocationInputs(),
          ..._createPurchaseOutsideCompoundVacationVillasInformationInputs(),
          ..._createPurchaseOutsideCompoundVacationVillasFinancialInputs(),
        ],
      ),
      StepperConfiguration(
        key: 'purchase_sell_outside_compound_purchasing_chalets',
        inputs: [
          ..._createPurchaseOutsideCompoundChaletsLocationInputs(),
          ..._createPurchaseOutsideCompoundChaletsInformationInputs(),
          ..._createPurchaseOutsideCompoundChaletsFinancialInputs(),
        ],
      ),
    ];
  }

  List<String> getPurchaseOutsideCompoundConfigurationKeys() {
    return [
      'purchase_sell_outside_compound_purchasing_apartments',
      'purchase_sell_outside_compound_purchasing_duplexes',
      'purchase_sell_outside_compound_purchasing_studios',
      'purchase_sell_outside_compound_purchasing_penthouses',
      'purchase_sell_outside_compound_purchasing_basements',
      'purchase_sell_outside_compound_purchasing_roofs',
      'purchase_sell_outside_compound_purchasing_villas',
      'purchase_sell_outside_compound_purchasing_administrative_units',
      'purchase_sell_outside_compound_purchasing_medical_clinics',
      'purchase_sell_outside_compound_purchasing_pharmacies',
      'purchase_sell_outside_compound_purchasing_commercial_stores',
      'purchase_sell_outside_compound_purchasing_factory_lands',
      'purchase_sell_outside_compound_purchasing_warehouse_lands',
      'purchase_sell_outside_compound_purchasing_residential_buildings',
      'purchase_sell_outside_compound_purchasing_residential_lands',
      'purchase_sell_outside_compound_purchasing_commercial_administrative_buildings',
      'purchase_sell_outside_compound_purchasing_commercial_administrative_lands',
      'purchase_sell_outside_compound_purchasing_vacation_villa',
      'purchase_sell_outside_compound_purchasing_chalets',
    ];
  }

  bool isPurchaseOutsideCompoundConfiguration(String key) {
    return key.contains('purchase_sell_outside_compound_purchasing_');
  }

  // ============================================================================
  // LOCATION INPUTS
  // ============================================================================

  List<InputConfig> _createPurchaseOutsideCompoundLocationInputsNoSuggestions() {
    return [
      const InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City'),
      const InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area'),
      const InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area'),
    ];
  }

  // ============================================================================
  // UNIT INFORMATION INPUTS
  // ============================================================================

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / شقة
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundApartmentsLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات الشقة بالترتيب المعتمد. الإطلالة والكماليات والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundApartmentsUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'floor', type: InputFieldType.select, label: 'Floor', options: floorTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMin', type: InputFieldType.number, label: 'Unit Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMax', type: InputFieldType.number, label: 'Unit Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'rooms', type: InputFieldType.number, label: 'Number of Rooms', requiredOverride: true),
      InputConfig(step: 3, name: 'bathRooms', type: InputFieldType.number, label: 'Number of Bathrooms', requiredOverride: true),
      InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: specialPurchaseUnitViewTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'finishingStatus', type: InputFieldType.select, label: 'Finishing Status', options: purchaseFinishingStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'otherAccessories', type: InputFieldType.multiSelect, label: 'Other Accessories', options: sellOutOtherAccessoriesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundApartmentsFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / دوبلكس
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundDuplexesLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات الدوبلكس بالترتيب المعتمد. الإطلالة والكماليات والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundDuplexesUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'floor', type: InputFieldType.select, label: 'Floor', options: floorTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMin', type: InputFieldType.number, label: 'Unit Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMax', type: InputFieldType.number, label: 'Unit Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'rooms', type: InputFieldType.number, label: 'Number of Rooms', requiredOverride: true),
      InputConfig(step: 3, name: 'bathRooms', type: InputFieldType.number, label: 'Number of Bathrooms', requiredOverride: true),
      InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: specialPurchaseUnitViewTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'finishingStatus', type: InputFieldType.select, label: 'Finishing Status', options: purchaseFinishingStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'otherAccessories', type: InputFieldType.multiSelect, label: 'Other Accessories', options: sellOutOtherAccessoriesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundDuplexesFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / ستديو
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundStudiosLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات الستديو بالترتيب المعتمد. الإطلالة والكماليات والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundStudiosUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'floor', type: InputFieldType.select, label: 'Floor', options: floorTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMin', type: InputFieldType.number, label: 'Unit Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMax', type: InputFieldType.number, label: 'Unit Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: specialPurchaseUnitViewTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'finishingStatus', type: InputFieldType.select, label: 'Finishing Status', options: purchaseFinishingStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'otherAccessories', type: InputFieldType.multiSelect, label: 'Other Accessories', options: sellOutOtherAccessoriesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundStudiosFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / بنت هاوس
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundPenthousesLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات البنت هاوس بالترتيب المعتمد. الإطلالة والكماليات والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundPenthousesUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'unitAreaMin', type: InputFieldType.number, label: 'Unit Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMax', type: InputFieldType.number, label: 'Unit Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'rooms', type: InputFieldType.number, label: 'Number of Rooms', requiredOverride: true),
      InputConfig(step: 3, name: 'bathRooms', type: InputFieldType.number, label: 'Number of Bathrooms', requiredOverride: true),
      InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: specialPurchaseUnitViewTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'finishingStatus', type: InputFieldType.select, label: 'Finishing Status', options: purchaseFinishingStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'otherAccessories', type: InputFieldType.multiSelect, label: 'Other Accessories', options: sellOutOtherAccessoriesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundPenthousesFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / بيزمنت
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundBasementsLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات البيزمنت بالترتيب المعتمد. الإطلالة والكماليات والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundBasementsUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'unitAreaMin', type: InputFieldType.number, label: 'Unit Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMax', type: InputFieldType.number, label: 'Unit Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitStatus', type: InputFieldType.select, label: 'Unit Status', options: basementUnitLayoutStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'rooms', type: InputFieldType.number, label: 'Number of Rooms', requiredOverride: true),
      InputConfig(step: 3, name: 'bathRooms', type: InputFieldType.number, label: 'Number of Bathrooms', requiredOverride: true),
      InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: specialPurchaseUnitViewTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'finishingStatus', type: InputFieldType.select, label: 'Finishing Status', options: purchaseFinishingStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'otherAccessories', type: InputFieldType.multiSelect, label: 'Other Accessories', options: sellOutOtherAccessoriesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundBasementsFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / روف
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundRoofsLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات الوحدة بالترتيب المعتمد.
  List<InputConfig> _createPurchaseOutsideCompoundRoofsUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'unitAreaMin', type: InputFieldType.number, label: 'Unit Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMax', type: InputFieldType.number, label: 'Unit Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitStatus', type: InputFieldType.select, label: 'Unit Status', options: purchaseRoofUnitLayoutStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'buildingLayoutStatus', type: InputFieldType.select, label: 'Building Layout Status', options: buildingLayoutStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'rooms', type: InputFieldType.number, label: 'Number of Rooms', requiredOverride: true),
      InputConfig(step: 3, name: 'bathRooms', type: InputFieldType.number, label: 'Number of Bathrooms', requiredOverride: true),
      InputConfig(step: 3, name: 'finishingStatus', type: InputFieldType.select, label: 'Finishing Status', options: purchaseFinishingStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'otherAccessories', type: InputFieldType.multiSelect, label: 'Other Accessories', options: sellOutOtherAccessoriesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundRoofsFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / فيلا
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundVillasLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات الفيلا بالترتيب المعتمد. مساحة المبنى والإطلالة والكماليات والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundVillasUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'numberOfFloors', type: InputFieldType.number, label: 'Number of Floors', requiredOverride: true),
      InputConfig(step: 3, name: 'groundAreaMin', type: InputFieldType.number, label: 'Ground Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'groundAreaMax', type: InputFieldType.number, label: 'Ground Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'buildingAreaMin', type: InputFieldType.number, label: 'Building Area Min (m\u00B2)', requiredOverride: false),
      InputConfig(step: 3, name: 'buildingAreaMax', type: InputFieldType.number, label: 'Building Area Max (m\u00B2)', requiredOverride: false),
      InputConfig(step: 3, name: 'unitDesign', type: InputFieldType.select, label: 'Unit Design', options: unitDesignTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'buildingLayoutStatus', type: InputFieldType.select, label: 'Building Layout Status', options: purchaseBuildingStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: specialPurchaseUnitViewTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'finishingStatus', type: InputFieldType.select, label: 'Finishing Status', options: purchaseFinishingStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'otherAccessories', type: InputFieldType.multiSelect, label: 'Other Accessories', options: sellOutOtherAccessoriesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundVillasFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / وحدة إدارية
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundAdministrativeUnitsLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات الوحدة الإدارية بالترتيب المعتمد. الإطلالة والكماليات والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundAdministrativeUnitsUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'floor', type: InputFieldType.select, label: 'Floor', options: floorTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMin', type: InputFieldType.number, label: 'Unit Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMax', type: InputFieldType.number, label: 'Unit Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'rooms', type: InputFieldType.number, label: 'Number of Rooms', requiredOverride: true),
      InputConfig(step: 3, name: 'bathRooms', type: InputFieldType.number, label: 'Number of Bathrooms', requiredOverride: true),
      InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: specialPurchaseUnitViewTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'finishingStatus', type: InputFieldType.select, label: 'Finishing Status', options: purchaseFinishingStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'otherAccessories', type: InputFieldType.multiSelect, label: 'Other Accessories', options: pharmacySellOutOtherAccessoriesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundAdministrativeUnitsFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / عيادة طبية
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundMedicalClinicsLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات العيادة الطبية بالترتيب المعتمد. الإطلالة والكماليات والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundMedicalClinicsUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'floor', type: InputFieldType.select, label: 'Floor', options: floorTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMin', type: InputFieldType.number, label: 'Unit Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMax', type: InputFieldType.number, label: 'Unit Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'rooms', type: InputFieldType.number, label: 'Number of Rooms', requiredOverride: true),
      InputConfig(step: 3, name: 'bathRooms', type: InputFieldType.number, label: 'Number of Bathrooms', requiredOverride: true),
      InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: specialPurchaseUnitViewTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'finishingStatus', type: InputFieldType.select, label: 'Finishing Status', options: purchaseFinishingStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'otherAccessories', type: InputFieldType.multiSelect, label: 'Other Accessories', options: pharmacySellOutOtherAccessoriesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundMedicalClinicsFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / صيدلية
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundPharmaciesLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات الصيدلية بالترتيب المعتمد. الإطلالة والكماليات والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundPharmaciesUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'floor', type: InputFieldType.select, label: 'Floor', options: floorTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMin', type: InputFieldType.number, label: 'Unit Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMax', type: InputFieldType.number, label: 'Unit Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: specialPurchaseUnitViewTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'finishingStatus', type: InputFieldType.select, label: 'Finishing Status', options: purchaseSpecificFinishingStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'fitOutCondition', type: InputFieldType.select, label: 'Fit Out Condition', options: fitOutConditionTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'otherAccessories', type: InputFieldType.multiSelect, label: 'Other Accessories', options: pharmacySellOutOtherAccessoriesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundPharmaciesFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / محل تجاري
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundCommercialStoresLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات المحل بالترتيب المعتمد. الدور والإطلالة والكماليات والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundCommercialStoresUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'floor', type: InputFieldType.select, label: 'Floor', options: floorTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'unitAreaMin', type: InputFieldType.number, label: 'Unit Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitAreaMax', type: InputFieldType.number, label: 'Unit Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: specialPurchaseUnitViewTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'finishingStatus', type: InputFieldType.select, label: 'Finishing Status', options: purchaseFinishingStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'shopActivity', type: InputFieldType.text, label: 'Activity', requiredOverride: true),
      InputConfig(step: 3, name: 'otherAccessories', type: InputFieldType.multiSelect, label: 'Other Accessories', options: pharmacySellOutOtherAccessoriesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — السعر إجباري، ونظام السداد اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundCommercialStoresFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: false),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / مصنع او ارض مصنع
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundFactoryLandsLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات المصنع بالترتيب المعتمد. مساحة المبنى والكماليات والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundFactoryLandsUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'groundAreaMin', type: InputFieldType.number, label: 'Ground Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'groundAreaMax', type: InputFieldType.number, label: 'Ground Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'buildingAreaMin', type: InputFieldType.number, label: 'Building Area Min (m\u00B2)', requiredOverride: false),
      InputConfig(step: 3, name: 'buildingAreaMax', type: InputFieldType.number, label: 'Building Area Max (m\u00B2)', requiredOverride: false),
      InputConfig(step: 3, name: 'shopActivity', type: InputFieldType.text, label: 'Activity', requiredOverride: true),
      InputConfig(step: 3, name: 'groundStatus', type: InputFieldType.select, label: 'Ground Status', options: groundLayoutStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'fitOutCondition', type: InputFieldType.select, label: 'Fit Out Condition', options: fitOutConditionTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'otherAccessories', type: InputFieldType.multiSelect, label: 'Other Accessories', options: sellOutOtherAccessoriesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundFactoryLandsFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / مخزن او ارض مخزن
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundWarehouseLandsLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات المخزن بالترتيب المعتمد. مساحة المبنى والكماليات والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundWarehouseLandsUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'groundAreaMin', type: InputFieldType.number, label: 'Ground Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'groundAreaMax', type: InputFieldType.number, label: 'Ground Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'buildingAreaMin', type: InputFieldType.number, label: 'Building Area Min (m\u00B2)', requiredOverride: false),
      InputConfig(step: 3, name: 'buildingAreaMax', type: InputFieldType.number, label: 'Building Area Max (m\u00B2)', requiredOverride: false),
      InputConfig(step: 3, name: 'shopActivity', type: InputFieldType.text, label: 'Activity', requiredOverride: true),
      InputConfig(step: 3, name: 'groundStatus', type: InputFieldType.select, label: 'Ground Status', options: groundLayoutStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'fitOutCondition', type: InputFieldType.select, label: 'Fit Out Condition', options: fitOutConditionTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'otherAccessories', type: InputFieldType.multiSelect, label: 'Other Accessories', options: sellOutOtherAccessoriesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundWarehouseLandsFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / عمارة سكنية
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundResidentialBuildingsLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات العمارة بالترتيب المعتمد. مساحة المبنى والإطلالة اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundResidentialBuildingsUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'groundAreaMin', type: InputFieldType.number, label: 'Ground Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'groundAreaMax', type: InputFieldType.number, label: 'Ground Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'buildingAreaMin', type: InputFieldType.number, label: 'Building Area Min (m\u00B2)', requiredOverride: false),
      InputConfig(step: 3, name: 'buildingAreaMax', type: InputFieldType.number, label: 'Building Area Max (m\u00B2)', requiredOverride: false),
      InputConfig(step: 3, name: 'buildingLayoutStatus', type: InputFieldType.select, label: 'Building Layout Status', options: purchaseBuildingStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'unitDesign', type: InputFieldType.select, label: 'Unit Design', options: unitDesignTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'finishingStatus', type: InputFieldType.select, label: 'Finishing Status', options: rentalinFinishingStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: specialPurchaseUnitViewTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'unitDescription', type: InputFieldType.select, label: 'Ground Description', options: unitDescriptionTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'otherAccessories', type: InputFieldType.multiSelect, label: 'Other Accessories', options: sellOutOtherAccessoriesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundResidentialBuildingsFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / ارض سكنية
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundResidentialLandsLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات الأرض بالترتيب المعتمد. مساحة المبنى والإطلالة والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundResidentialLandsUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'groundAreaMin', type: InputFieldType.number, label: 'Ground Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'groundAreaMax', type: InputFieldType.number, label: 'Ground Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'buildingAreaMin', type: InputFieldType.number, label: 'Building Area Min (m\u00B2)', requiredOverride: false),
      InputConfig(step: 3, name: 'buildingAreaMax', type: InputFieldType.number, label: 'Building Area Max (m\u00B2)', requiredOverride: false),
      InputConfig(step: 3, name: 'groundStatus', type: InputFieldType.select, label: 'Ground Status', options: groundLayoutStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: specialPurchaseUnitViewTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'unitDescription', type: InputFieldType.select, label: 'Ground Description', options: unitDescriptionTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseLandDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundResidentialLandsFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / مبنى إداري تجاري
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundCommercialAdministrativeBuildingsLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات المبنى والأرض بالترتيب المعتمد. مساحة المبنى والإطلالة والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundCommercialAdministrativeBuildingsUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'groundStatus', type: InputFieldType.select, label: 'Ground Status', options: groundLayoutStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'groundAreaMin', type: InputFieldType.number, label: 'Ground Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'groundAreaMax', type: InputFieldType.number, label: 'Ground Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'buildingAreaMin', type: InputFieldType.number, label: 'Building Area Min (m\u00B2)', requiredOverride: false),
      InputConfig(step: 3, name: 'buildingAreaMax', type: InputFieldType.number, label: 'Building Area Max (m\u00B2)', requiredOverride: false),
      InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: specialPurchaseUnitViewTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'unitDescription', type: InputFieldType.select, label: 'Ground Description', options: unitDescriptionTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'activity', type: InputFieldType.select, label: 'Activity', options: activityTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundCommercialAdministrativeBuildingsFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / اراضي ادارية تجارية
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundCommercialAdministrativeLandsLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات الأرض بالترتيب المعتمد. مساحة المبنى والإطلالة والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundCommercialAdministrativeLandsUnitInformationInputs() {
    return const [
      InputConfig(step: 3, name: 'groundStatus', type: InputFieldType.select, label: 'Ground Status', options: groundLayoutStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'groundAreaMin', type: InputFieldType.number, label: 'Ground Area Min (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'groundAreaMax', type: InputFieldType.number, label: 'Ground Area Max (m\u00B2)', requiredOverride: true),
      InputConfig(step: 3, name: 'buildingAreaMin', type: InputFieldType.number, label: 'Building Area Min (m\u00B2)', requiredOverride: false),
      InputConfig(step: 3, name: 'buildingAreaMax', type: InputFieldType.number, label: 'Building Area Max (m\u00B2)', requiredOverride: false),
      InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: specialPurchaseUnitViewTypesOptions, requiredOverride: false),
      InputConfig(step: 3, name: 'unitDescription', type: InputFieldType.select, label: 'Ground Description', options: unitDescriptionTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'activity', type: InputFieldType.select, label: 'Activity', options: activityTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseLandDeliveryStatusTypesOptions, requiredOverride: true),
      InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundCommercialAdministrativeLandsFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / فيلا مصيفية
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundVacationVillasLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات الفيلا المصيفية بالترتيب المعتمد. اسم القرية وعدد الطوابق والإطلالة والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundVacationVillasInformationInputs() {
    return [
      const InputConfig(step: 3, name: 'villageName', type: InputFieldType.text, label: 'Village Name', requiredOverride: false),
      InputConfig(step: 3, name: 'subUnitType', type: InputFieldType.select, label: 'SubUnit Type', options: getSubUnitOptions('vacation_villas'), requiredOverride: true),
      const InputConfig(step: 3, name: 'unitAreaMin', type: InputFieldType.number, label: 'Unit Area Min (m\u00B2)', requiredOverride: true),
      const InputConfig(step: 3, name: 'unitAreaMax', type: InputFieldType.number, label: 'Unit Area Max (m\u00B2)', requiredOverride: true),
      const InputConfig(step: 3, name: 'numberOfFloors', type: InputFieldType.number, label: 'Number of Floors', requiredOverride: false),
      const InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: purchaseVacationUnitViewTypesOptions, requiredOverride: false),
      const InputConfig(step: 3, name: 'rooms', type: InputFieldType.number, label: 'Number of Rooms', requiredOverride: true),
      const InputConfig(step: 3, name: 'bathRooms', type: InputFieldType.number, label: 'Number of Bathrooms', requiredOverride: true),
      const InputConfig(step: 3, name: 'finishingStatus', type: InputFieldType.select, label: 'Finishing Status', options: purchaseFinishingStatusTypesOptions, requiredOverride: true),
      const InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      const InputConfig(step: 3, name: 'furnishingStatus', type: InputFieldType.select, label: 'Furnishing Status', options: furnishingStatusOptions, requiredOverride: true),
      const InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — نظام السداد والسعر، كلهم إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundVacationVillasFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'paymentMethod', type: InputFieldType.select, label: 'Payment Method', options: paymentMethodOptions, requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }

  // ==========================================================================
  // شراء بيع خارج كمبوند / شراء / شاليه مصيفي
  // بيلدرز خاصة بالمفتاح ده لوحده عشان متأثرش على أي مفتاح تاني.
  // ==========================================================================

  /// خطوة 2 — المدينة والمنطقة (إجباري) والمنطقة الفرعية (اختياري).
  List<InputConfig> _createPurchaseOutsideCompoundChaletsLocationInputs() {
    return const [
      InputConfig(step: 2, name: 'cityId', type: InputFieldType.select, label: 'City', requiredOverride: true),
      InputConfig(step: 2, name: 'areaId', type: InputFieldType.select, label: 'Area', requiredOverride: true),
      InputConfig(step: 2, name: 'subAreaId', type: InputFieldType.select, label: 'Sub Area', requiredOverride: false),
    ];
  }

  /// خطوة 3 — بيانات الشاليه بالترتيب المعتمد. اسم القرية والإطلالة والملاحظات اختياري.
  List<InputConfig> _createPurchaseOutsideCompoundChaletsInformationInputs() {
    return [
      const InputConfig(step: 3, name: 'villageName', type: InputFieldType.text, label: 'Village Name', requiredOverride: false),
      InputConfig(step: 3, name: 'subUnitType', type: InputFieldType.select, label: 'SubUnit Type', options: getSubUnitOptions('chalet'), requiredOverride: true),
      const InputConfig(step: 3, name: 'unitAreaMin', type: InputFieldType.number, label: 'Unit Area Min (m\u00B2)', requiredOverride: true),
      const InputConfig(step: 3, name: 'unitAreaMax', type: InputFieldType.number, label: 'Unit Area Max (m\u00B2)', requiredOverride: true),
      const InputConfig(step: 3, name: 'floor', type: InputFieldType.select, label: 'Floor', options: floorTypesOptions, requiredOverride: true),
      const InputConfig(step: 3, name: 'rooms', type: InputFieldType.number, label: 'Number of Rooms', requiredOverride: true),
      const InputConfig(step: 3, name: 'bathRooms', type: InputFieldType.number, label: 'Number of Bathrooms', requiredOverride: true),
      const InputConfig(step: 3, name: 'unitView', type: InputFieldType.select, label: 'View', options: purchaseVacationUnitViewTypesOptions, requiredOverride: false),
      const InputConfig(step: 3, name: 'finishingStatus', type: InputFieldType.select, label: 'Finishing Status', options: purchaseChaletsOutsideFinishingStatusTypesOptions, requiredOverride: true),
      const InputConfig(step: 3, name: 'furnishingStatus', type: InputFieldType.select, label: 'Furnishing Status', options: allFurnishingStatusOptions, requiredOverride: true),
      const InputConfig(step: 3, name: 'deliveryStatus', type: InputFieldType.select, label: 'Delivery Status', options: purchaseDeliveryStatusTypesOptions, requiredOverride: true),
      const InputConfig(step: 3, name: 'notes', type: InputFieldType.textarea, label: 'Notes', requiredOverride: false),
    ];
  }

  /// خطوة 4 — السعر، الاتنين إجباري.
  List<InputConfig> _createPurchaseOutsideCompoundChaletsFinancialInputs() {
    return const [
      InputConfig(step: 4, name: 'averageUnitPriceMin', type: InputFieldType.number, label: 'Average Unit Price Min', requiredOverride: true),
      InputConfig(step: 4, name: 'averageUnitPriceMax', type: InputFieldType.number, label: 'Average Unit Price Max', requiredOverride: true),
    ];
  }
}
