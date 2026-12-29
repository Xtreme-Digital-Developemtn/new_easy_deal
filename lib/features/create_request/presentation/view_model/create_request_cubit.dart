import 'dart:io';
import 'package:easy_deal/core/extensions/log_util.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../main_imports.dart';
import '../../data/models/category_model.dart';
import '../../data/models/sub_areas_model.dart';
import '../../data/repos/create_request_repo.dart';
import '../../data/stepper_config/stepper_config_factory.dart';
import '../../data/stepper_config/input_config_model.dart';
import '../../../search/data/models/cities_model.dart';
import '../../../search/data/models/areas_model.dart';
import 'create_request_states.dart';

class CreateRequestCubit extends Cubit<CreateRequestStates> {
  CreateRequestCubit(this.createRequestRepo) : super(CreateRequestInitState());

  CreateRequestRepo? createRequestRepo;
  final StepperConfigFactory configFactory = StepperConfigFactory();

  // ========================================================================
  // Dynamic form values (replaces individual field selection)
  // ========================================================================
  Map<String, dynamic> formValues = {};
  Map<String, dynamic> formErrors = {};
  bool validationAttempted = false;

  void setFormValue(String name, dynamic value) {
    formValues[name] = value;
    formErrors.remove(name);

    _validateUrlField(name, value);

    if (name == 'unitAreaMin' || name == 'unitAreaMax') {
      _validateAreaRange();
    }

    if (name == 'bathRooms') {
      _validateBathRooms(value);
    }

    _validateDateField(name, value);

    if (priceSuggestionGroups.containsKey(name)) {
      if (isChecked(name)) {
        for (final field in priceSuggestionGroups[name]!) {
          formErrors.remove(field);
        }
      }
      if (name == 'unitPriceSuggestions') requestPriceQuotes = isChecked(name);
    }

    if (name == 'averageUnitPriceMin' || name == 'averageUnitPriceMax' ||
        name == 'averageUnitPriceMonthlyMin' || name == 'averageUnitPriceMonthlyMax' ||
        name == 'averageUnitPriceDailyMin' || name == 'averageUnitPriceDailyMax') {
      _validatePriceRange(name);
    }

    // لو «التأمين المطلوب» رجع لـ شهر/شهرين، قيمة التأمين بتتخفي فبنفضّيها
    // عشان متتبعتش للسيرفر بقيمة قديمة.
    if (name == 'requiredInsurance' && !shouldShowRequiredInsuranceValue) {
      formValues.remove('requiredInsuranceValue');
      controllers['requiredInsuranceValue']?.clear();
      formErrors.remove('requiredInsuranceValue');
    }

    emit(FormValueChangedState());
  }

  /// التحقق من الروابط وأنت بتكتب: الرسالة تظهر فورًا لو النص مش رابط،
  /// وتختفي أول ما يبقى رابط صحيح.
  void _validateUrlField(String name, dynamic value) {
    final isUrlField = currentStepInputs
        .any((i) => i.name == name && i.type == InputFieldType.url);
    if (!isUrlField) return;
    final val = value?.toString() ?? '';
    if (val.trim().isNotEmpty && !_isValidUrl(val.trim())) {
      formErrors[name] = LangKeys.validUrlRequired.tr();
    } else {
      formErrors.remove(name);
    }
  }

  void _validateAreaRange() {
    final minArea = double.tryParse(getFormValueString('unitAreaMin') ?? '');
    final maxArea = double.tryParse(getFormValueString('unitAreaMax') ?? '');
    if (minArea != null && maxArea != null && minArea > maxArea) {
      formErrors['unitAreaMin'] = 'لا يمكن أن يكون الحد الأدنى لمساحة الوحدة أكبر من الحد الأقصى لها';
    } else {
      formErrors.remove('unitAreaMin');
    }
  }

  /// الحد الأقصى المسموح به في حقول العدد (الغرف / الحمامات).
  static const int maxCountAllowed = 100;

  void _validateBathRooms(dynamic value) {
    final val = int.tryParse(value?.toString() ?? '');
    if (val != null && val > maxCountAllowed) {
      formErrors['bathRooms'] = 'تجاوز الحد الأقصى للعدد المسموح به ($maxCountAllowed)';
    } else {
      formErrors.remove('bathRooms');
    }
  }

  /// حقول التاريخ لازم تكون اليوم أو في المستقبل (تاريخ التسليم / تواريخ الإيجار).
  void _validateDateField(String name, dynamic value) {
    final isDateField = currentStepInputs
        .any((i) => i.name == name && i.type == InputFieldType.date);
    if (!isDateField) return;
    final error = _dateError(value?.toString());
    if (error != null) {
      formErrors[name] = error;
    } else {
      formErrors.remove(name);
    }
  }

  /// بترجّع رسالة الخطأ لو التاريخ في الماضي، وإلا null.
  String? _dateError(String? raw) {
    final val = raw?.trim() ?? '';
    if (val.isEmpty) return null;
    final parsed = DateTime.tryParse(val);
    if (parsed == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = DateTime(parsed.year, parsed.month, parsed.day);
    return picked.isBefore(today) ? LangKeys.minDateRequired.tr() : null;
  }

  /// أخطاء الحدود والمدى (مش أخطاء «حقل مطلوب») — بتتجمّع لوحدها عشان
  /// التحقق العام ما يمسحهاش وهو بيعيد بناء قائمة الأخطاء.
  Map<String, String> _collectRangeErrors() {
    final errors = <String, String>{};

    final minArea = double.tryParse(getFormValueString('unitAreaMin') ?? '');
    final maxArea = double.tryParse(getFormValueString('unitAreaMax') ?? '');
    if (minArea != null && maxArea != null && minArea > maxArea) {
      errors['unitAreaMin'] =
          'لا يمكن أن يكون الحد الأدنى لمساحة الوحدة أكبر من الحد الأقصى لها';
    }

    const pricePairs = <List<String>>[
      ['averageUnitPriceMin', 'averageUnitPriceMax', ''],
      ['averageUnitPriceMonthlyMin', 'averageUnitPriceMonthlyMax', 'الشهري'],
      ['averageUnitPriceDailyMin', 'averageUnitPriceDailyMax', 'اليومي'],
    ];
    for (final pair in pricePairs) {
      final minVal = double.tryParse(getFormValueString(pair[0]) ?? '');
      final maxVal = double.tryParse(getFormValueString(pair[1]) ?? '');
      if (minVal != null && maxVal != null && minVal > maxVal) {
        final suffix = pair[2].isNotEmpty ? ' (${pair[2]})' : '';
        errors[pair[0]] = 'لا يمكن أن يكون الحد الأدنى$suffix أكبر من الحد الأقصى لها';
      }
    }

    final baths = int.tryParse(getFormValueString('bathRooms') ?? '');
    if (baths != null && baths > maxCountAllowed) {
      errors['bathRooms'] = 'تجاوز الحد الأقصى للعدد المسموح به ($maxCountAllowed)';
    }

    for (final input in currentStepInputs) {
      if (input.type != InputFieldType.date) continue;
      final error = _dateError(getFormValueString(input.name));
      if (error != null) errors[input.name] = error;
    }

    return errors;
  }

  void _validatePriceRange(String name) {
    String minKey, maxKey, label;
    if (name.contains('Monthly')) {
      minKey = 'averageUnitPriceMonthlyMin';
      maxKey = 'averageUnitPriceMonthlyMax';
      label = 'الشهري';
    } else if (name.contains('Daily')) {
      minKey = 'averageUnitPriceDailyMin';
      maxKey = 'averageUnitPriceDailyMax';
      label = 'اليومي';
    } else {
      minKey = 'averageUnitPriceMin';
      maxKey = 'averageUnitPriceMax';
      label = '';
    }

    final minVal = double.tryParse(getFormValueString(minKey) ?? '');
    final maxVal = double.tryParse(getFormValueString(maxKey) ?? '');
    if (minVal != null && maxVal != null && minVal > maxVal) {
      final suffix = label.isNotEmpty ? ' ($label)' : '';
      formErrors[minKey] = 'لا يمكن أن يكون الحد الأدنى$suffix أكبر من الحد الأقصى لها';
    } else {
      formErrors.remove(minKey);
    }
  }

  dynamic getFormValue(String name) => formValues[name];
  String? getFormValueString(String name) => formValues[name]?.toString();
  List<String> getFormValueList(String name) {
    final v = formValues[name];
    if (v is List) return v.cast<String>();
    if (v is String && v.isNotEmpty) return [v];
    return [];
  }

  String? getFieldError(InputConfig config) {
    return formErrors[config.name] as String?;
  }

  bool _isFieldEmpty(String name) {
    final v = formValues[name];
    if (v == null) return true;
    if (v is String && v.trim().isEmpty) return true;
    if (v is List && v.isEmpty) return true;
    return false;
  }

  bool _isValidUrl(String value) {
    return Uri.tryParse(value)?.hasScheme == true && value.contains('.');
  }

  /// كل مجموعة أسعار ومعاها الشيك بوكس اللي بيطلب مقترحات السعر من الوسيط.
  static const Map<String, List<String>> priceSuggestionGroups = {
    'unitPriceSuggestions': [
      'averageUnitPriceMin',
      'averageUnitPriceMax',
      'unitPrice',
    ],
    'averageUnitPriceMonthlySuggestions': [
      'averageUnitPriceMonthlyMin',
      'averageUnitPriceMonthlyMax',
      'unitPriceMonthly',
    ],
    'unitPriceMonthlySuggestions': [
      'averageUnitPriceMonthlyMin',
      'averageUnitPriceMonthlyMax',
      'unitPriceMonthly',
    ],
    'averageUnitPriceDailySuggestions': [
      'averageUnitPriceDailyMin',
      'averageUnitPriceDailyMax',
      'unitPriceDaily',
    ],
    'unitPriceDailySuggestions': [
      'averageUnitPriceDailyMin',
      'averageUnitPriceDailyMax',
      'unitPriceDaily',
    ],
  };

  bool isChecked(String name) {
    final v = formValues[name];
    if (v is bool) return v;
    final s = v?.toString();
    return s == 'true' || s == '1';
  }

  /// true لو حقل السعر ده بقى اختياري لأن المستخدم فعّل «أطلب مقترحات بالسعر».
  bool isPriceOptionalBySuggestion(String fieldName) {
    for (final entry in priceSuggestionGroups.entries) {
      if (!entry.value.contains(fieldName)) continue;
      if (isChecked(entry.key)) return true;
    }
    return false;
  }

  /// رسالة «مطلوب» بتبقى باسم الحقل نفسه في حقول الأسعار عشان تفرق بين
  /// الحد الأدنى والحد الأقصى (والشهري واليومي).
  String _requiredMessageFor(InputConfig input) {
    final isPriceField = priceSuggestionGroups.values
        .any((fields) => fields.contains(input.name));
    if (isPriceField) return '${input.label.tr()} مطلوب.';
    return LangKeys.fieldRequired.tr();
  }

  bool validateCurrentStep() {
    validationAttempted = true;
    final inputs = currentStepInputs;
    final errors = <String, String>{};

    if (currentStepNumber == 2) {
      if (selectedCityObj == null) errors['cityId'] = LangKeys.fieldRequired.tr();
      if (selectedAreaObj == null) errors['areaId'] = LangKeys.fieldRequired.tr();
    }




    final hidden = _hiddenUnitFieldsForValidation;
    for (final input in inputs) {
      if (hidden.contains(input.name) || _isHiddenPriceField(input.name)) continue;
      // حقول السعر بتبقى اختيارية لو المستخدم طالب مقترحات بالسعر من الوسيط.
      if (isPriceOptionalBySuggestion(input.name)) continue;

      if (input.type == InputFieldType.url) {
        final val = getFormValueString(input.name);
        if (val != null && val.isNotEmpty && !_isValidUrl(val)) {
          errors[input.name] = LangKeys.validUrlRequired.tr();
        } else if (input.required && (val == null || val.trim().isEmpty)) {
          errors[input.name] = _requiredMessageFor(input);
        }
      } else {
        if (!input.required) continue;
        if (input.type == InputFieldType.text || input.type == InputFieldType.number || input.type == InputFieldType.textarea) {
          if (_isFieldEmpty(input.name) || (getFormValueString(input.name)?.trim().isEmpty == true)) {
            errors[input.name] = _requiredMessageFor(input);
          }
        } else if (input.type == InputFieldType.select) {
          if (_isFieldEmpty(input.name)) {
            errors[input.name] = _requiredMessageFor(input);
          }
        } else if (input.type == InputFieldType.date) {
          if (_isFieldEmpty(input.name)) {
            errors[input.name] = _requiredMessageFor(input);
          }
        }
      }
    }

    // أخطاء الحدود/المدى بتتضاف بعد الحقول المطلوبة عشان متتمسحش.
    errors.addAll(_collectRangeErrors());

    formErrors = errors;
    emit(FormValidationState());
    return errors.isEmpty;
  }

  /// عناوين الحقول اللي فيها أخطاء في الخطوة الحالية — للرسالة الجامعة.
  List<String> get currentStepErrorLabels {
    final labels = <String>[];
    final seen = <String>{};
    for (final input in currentStepInputs) {
      if (formErrors.containsKey(input.name) && seen.add(input.name)) {
        labels.add(input.label.tr());
      }
    }
    for (final key in formErrors.keys) {
      if (seen.add(key)) labels.add(_fallbackLabelFor(key));
    }
    return labels;
  }

  String _fallbackLabelFor(String name) {
    switch (name) {
      case 'cityId':
        return LangKeys.city.tr();
      case 'areaId':
        return LangKeys.area.tr();
      default:
        return name;
    }
  }

  // ========================================================================
  // Controllers (for text fields)
  // ========================================================================
  final Map<String, TextEditingController> controllers = {};

  TextEditingController getOrCreateController(String name) {
    if (!controllers.containsKey(name)) {
      controllers[name] = TextEditingController();
    }
    return controllers[name]!;
  }

  void syncControllerToFormValue(String name) {
    final c = controllers[name];
    if (c != null && c.text.isNotEmpty) {
      formValues[name] = c.text;
    }
  }

  // ========================================================================
  // File fields
  // ========================================================================
  final ImagePicker picker = ImagePicker();
  File? mainImage;
  File? unitInMasterPlanImage;
  List<File> galleryImages = [];
  File? video;

  Future<void> pickUnitInMasterPlanImage({required CreateRequestStates newEmit}) async {
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        unitInMasterPlanImage = File(pickedFile.path);
        emit(newEmit);
      }
    } catch (e) {
      emit(UploadImageErrorState());
    }
  }

  void clearUnitInMasterPlanImage({required CreateRequestStates newEmit}) {
    unitInMasterPlanImage = null;
    emit(newEmit);
  }

  Future<void> pickMainImage({required CreateRequestStates newEmit}) async {
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        mainImage = File(pickedFile.path);
        emit(newEmit);
      }
    } catch (e) {
      emit(UploadImageErrorState());
    }
  }

  void clearMainImage({required CreateRequestStates newEmit}) {
    mainImage = null;
    emit(newEmit);
  }

  Future<void> pickGalleryImages({required CreateRequestStates newEmit}) async {
    try {
      final List<XFile> pickedFiles = await picker.pickMultiImage(
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (pickedFiles.isNotEmpty) {
        galleryImages = pickedFiles.map((f) => File(f.path)).toList();
        emit(newEmit);
      }
    } catch (e) {
      emit(UploadImageErrorState());
    }
  }

  void clearGalleryImages({required CreateRequestStates newEmit}) {
    galleryImages = [];
    emit(newEmit);
  }

  Future<void> pickVideo({required CreateRequestStates newEmit}) async {
    try {
      final XFile? pickedFile = await picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 2),
      );
      if (pickedFile != null) {
        video = File(pickedFile.path);
        emit(newEmit);
      }
    } catch (e) {
      emit(UploadImageErrorState());
    }
  }

  void clearVideo({required CreateRequestStates newEmit}) {
    video = null;
    emit(newEmit);
  }

  // ========================================================================
  // Legacy field selections (kept for backward compat with existing widgets)
  // ========================================================================
  String? selectedSpecializationValue;
  String? selectedSpecializationLabel;
  String? selectedDealTypeValue;
  String? selectedDealTypeLabel;
  String? selectedUnitTypeValue;
  String? selectedUnitTypeLabel;

  // Legacy individual field values
  String? selectedPaymentSystem;
  String? selectedTheUnitView;
  String? selectedFinishingCondition;
  String? selectedDeliveryStatus;
  String? selectedOtherLuxuries;
  String? selectedFloor;

  // Legacy controllers
  var addressCon = TextEditingController();
  var locationLinkCon = TextEditingController();
  var unitAreaMinCon = TextEditingController();
  var unitAreaMaxCon = TextEditingController();
  var propertyNumberCon = TextEditingController();
  var unitNumberCon = TextEditingController();
  var numberOfRoomsCon = TextEditingController();
  var bathroomsCon = TextEditingController();
  var notesCon = TextEditingController();
  var otherSubAreaCon = TextEditingController();
  var priceMinCon = TextEditingController();
  var priceMaxCon = TextEditingController();
  bool requestPriceQuotes = false;
  bool areaSuggestions = false;
  bool isSubAreaOther = false;

  void toggleAreaSuggestions(bool? value) {
    areaSuggestions = value ?? false;
    emit(AreaSuggestionsState());
  }

  void toggleRequestPriceQuotes(bool? value) {
    requestPriceQuotes = value ?? false;
    emit(RequestPriceQuotesState());
  }

  void selectSubAreaOther() {
    isSubAreaOther = true;
    selectedSubAreaObj = null;
    formValues.remove('subAreaId');
    emit(SelectSubAreaState());
  }

  List<CategoryModel> categories = [
    CategoryModel(id: 1, name: LangKeys.buyingPropertyPart1.tr(), des: "", image: SvgImages.house),
    CategoryModel(id: 2, name: LangKeys.propertyRentalPart1.tr(), des: "", image: SvgImages.key),
    CategoryModel(id: 3, name: LangKeys.propertyForSalePart1.tr(), des: "", image: SvgImages.buy),
    CategoryModel(id: 4, name: LangKeys.rentingPropertyPart1.tr(), des: "", image: SvgImages.transfer),
    // CategoryModel(id: 5, name: LangKeys.rentHotelUnitPart1.tr(), des: "", image: SvgImages.hands),
    // CategoryModel(id: 6, name: LangKeys.rentingHotelUnitPart1.tr(), des: "", image: SvgImages.welfare),
  ];

  int selectedIndex = -1;
  void selectCategory(int index) { selectedIndex = index; emit(CategorySelectedState(selectedIndex)); }

  void selectSpecialization({String? value, String? label}) {
    selectedSpecializationValue = value;
    selectedSpecializationLabel = label;
    selectedDealTypeLabel = null;
    selectedDealTypeValue = null;
    selectedUnitTypeLabel = null;
    selectedUnitTypeValue = null;
    emit(SelectSpecializationState());
  }

  void selectDealType({String? value, String? label}) {
    selectedDealTypeValue = value;
    selectedDealTypeLabel = label;
    selectedUnitTypeLabel = null;
    selectedUnitTypeValue = null;
    emit(SelectDealTypeState());
  }

  void selectUnitType({String? value, String? label}) {
    selectedUnitTypeValue = value;
    selectedUnitTypeLabel = label;
    emit(SelectUnitTypeState());
  }

  // ========================================================================
  // Step navigation
  // ========================================================================
  int currentStepNumber = 1;

  List<String> get titleNames {
    final names = <String>[
      LangKeys.orderSettings.tr(),
      LangKeys.siteInformation.tr(),
      LangKeys.unitData.tr(),
    ];

    final shouldSkipDoc = configFactory.shouldSkipStep4(selectedDealTypeValue);
    if (!shouldSkipDoc) {
      names.add(LangKeys.projectDocuments.tr());
    }
    names.add(LangKeys.financialInformation.tr());
    return names;
  }

  int get totalSteps {
    return configFactory.shouldSkipStep4(selectedDealTypeValue) ? 4 : 5;
  }

  int get adjustedCurrentStep => currentStepNumber;

  void moveNextStep(int step) {
    currentStepNumber = step;
    // الرسائل بتبدأ من جديد في كل خطوة.
    validationAttempted = false;
    formErrors = {};
    emit(MoveNextStepState());
  }

  // ========================================================================
  // Config key & inputs for current step
  // ========================================================================
  String get configKey => configFactory.getConfigKey(
    selectedSpecializationValue,
    selectedDealTypeValue,
    selectedUnitTypeValue,
  );

  List<InputConfig> get currentStepInputs {
    // لما خطوة المستندات بتتشال (شراء / استئجار)، آخر خطوة رقمها 4 بس
    // المعلومات المالية في بعض التركيبات متسجلة على 4 وفي غيرها على 5،
    // فبنجمع الاتنين ونشيل حقول الملفات عشان الخطوة متبقاش فاضية.
    if (!shouldShowStep4 && currentStepNumber == 4) {
      final merged = <InputConfig>[
        ...configFactory.getInputsForKey(configKey, 4),
        ...configFactory.getInputsForKey(configKey, 5),
      ].where((input) => input.type != InputFieldType.file);
      final seen = <String>{};
      return merged.where((input) => seen.add(input.name)).toList();
    }
    return configFactory.getInputsForKey(configKey, currentStepNumber);
  }

  List<InputConfig> getInputsForStep(int step) {
    return configFactory.getInputsForKey(configKey, step);
  }

  bool isCurrentStepComplete() {
    if (currentStepNumber == 1) {
      return selectedSpecializationValue != null &&
          selectedDealTypeValue != null &&
          selectedUnitTypeValue != null;
    }
    if (currentStepNumber == 2) {
      if (selectedCityObj == null || selectedAreaObj == null) return false;
    }
    if (currentStepNumber == 4 || currentStepNumber == 5) {
      final names = currentStepInputs.map((e) => e.name).toSet();
      if (names.contains('averageUnitPriceMin') && _isFieldEmpty('averageUnitPriceMin')) return false;
      if (names.contains('averageUnitPriceMax') && _isFieldEmpty('averageUnitPriceMax')) return false;
    }
    final hidden = _hiddenUnitFieldsForValidation;
    for (final input in currentStepInputs) {
      if (!input.required || hidden.contains(input.name) || _isHiddenPriceField(input.name)) continue;
      if (input.type == InputFieldType.file || input.type == InputFieldType.checkbox || input.type == InputFieldType.multiSelect) continue;
      if (_isFieldEmpty(input.name)) return false;
    }
    return true;
  }

  /// طلب شراء — مفيهوش عنوان تفصيلي ولا رابط موقع، دي حقول طلبات البيع بس.
  bool get isPurchaseRequest => selectedDealTypeValue == 'purchasing';

  bool get shouldShowStep4 => !configFactory.shouldSkipStep4(selectedDealTypeValue);
  bool get isInsideCompound => configFactory.getInsideCompoundPrivilege(selectedSpecializationValue);
  bool get isOutsideCompound => configFactory.getOutsideCompoundPrivilege(selectedSpecializationValue);
  bool get isSellInside => configFactory.isSellInsideCompound(selectedSpecializationValue, selectedDealTypeValue);
  bool get isRentOutOutside => configFactory.isRentOutOutsideCompound(selectedSpecializationValue, selectedDealTypeValue);
  bool get isRentInOutside => configFactory.isRentInOutsideCompound(selectedSpecializationValue, selectedDealTypeValue);

  bool get isInsideCompoundApartments =>
      configKey == 'rentals_inside_compound_rent_in_apartments' ||
      configKey == 'rentals_inside_compound_rent_out_apartments';

  static const List<String> _insideCompoundApartmentHotelFields = [
    'unitNumber',
    'buildingNumber',
    'unitArea',
    'rooms',
    'bathRooms',
    'floor',
    'unitView',
    'finishingStatus',
    'furnishingStatus',
    'otherAccessories',
    'notes',
  ];

  bool get shouldShowHotelUnitFields =>
      isInsideCompoundApartments && getFormValueString('subUnitType') == 'hotel_unit';

  /// إيجارات داخل كمبوند / استئجار / وحدة فندقية — ليه حالة حقول خاصة بيه.
  bool get isRentInInsideCompoundHotels =>
      configKey == 'rentals_inside_compound_rent_in_hotels';

  /// إيجارات داخل كمبوند / تأجير / وحدة فندقية — ليه حالة حقول خاصة بيه.
  bool get isRentOutInsideCompoundHotels =>
      configKey == 'rentals_inside_compound_rent_out_hotels';

  /// إيجارات خارج كمبوند / تأجير / وحدة فندقية — ليه حالة حقول خاصة بيه.
  bool get isRentOutOutsideCompoundHotels =>
      configKey == 'rentals_outside_compound_rent_out_hotels';

  /// إيجارات خارج كمبوند / استئجار / وحدة فندقية — ليه حالة حقول خاصة بيه.
  bool get isRentInOutsideCompoundHotels =>
      configKey == 'rentals_outside_compound_rent_in_hotels';

  /// ريسيل داخل كمبوند / شراء / شقة — ليه حالة حقول خاصة بيه.
  bool get isResaleInsideCompoundPurchasingApartments =>
      configKey == 'resale_inside_compound_purchasing_apartments';

  /// برايمري داخل كمبوند / شراء / شقة — ليه حالة حقول خاصة بيه.
  bool get isPrimaryInsideCompoundPurchasingApartments =>
      configKey == 'primary_inside_compound_purchasing_apartments';

  /// برايمري داخل كمبوند / شراء / ستاند الون فيلا — ليه حالة حقول خاصة بيه.
  bool get isPrimaryInsideCompoundPurchasingStandaloneVillas =>
      configKey == 'primary_inside_compound_purchasing_standalone_villas';

  /// برايمري داخل كمبوند / شراء / عيادة طبية — ليه حالة حقول خاصة بيه.
  bool get isPrimaryInsideCompoundPurchasingMedicalClinics =>
      configKey == 'primary_inside_compound_purchasing_medical_clinics';

  /// برايمري داخل كمبوند / شراء / مبنى إداري تجاري — ليه حالة حقول خاصة بيه.
  bool get isPrimaryInsideCompoundPurchasingCommercialAdminBuildings =>
      configKey == 'primary_inside_compound_purchasing_commercial_administrative_buildings';

  /// برايمري داخل كمبوند / شراء / اي فيلا — ليه حالة حقول خاصة بيه.
  bool get isPrimaryInsideCompoundPurchasingIVilla =>
      configKey == 'primary_inside_compound_purchasing_i_villa';

  /// برايمري داخل كمبوند / شراء / دوبلكس — ليه حالة حقول خاصة بيه.
  bool get isPrimaryInsideCompoundPurchasingDuplexes =>
      configKey == 'primary_inside_compound_purchasing_duplexes';

  /// برايمري داخل كمبوند / شراء / بنت هاوس — ليه حالة حقول خاصة بيه.
  bool get isPrimaryInsideCompoundPurchasingPenthouses =>
      configKey == 'primary_inside_compound_purchasing_penthouses';

  /// برايمري داخل كمبوند / شراء / صيدلية — ليه حالة حقول خاصة بيه.
  bool get isPrimaryInsideCompoundPurchasingPharmacies =>
      configKey == 'primary_inside_compound_purchasing_pharmacies';

  /// برايمري داخل كمبوند / شراء / شاليه مصيفي — ليه حالة حقول خاصة بيه.
  bool get isPrimaryInsideCompoundPurchasingChalets =>
      configKey == 'primary_inside_compound_purchasing_chalets';

  /// برايمري داخل كمبوند / شراء / تاون هاوس — ليه حالة حقول خاصة بيه.
  bool get isPrimaryInsideCompoundPurchasingTownHouses =>
      configKey == 'primary_inside_compound_purchasing_town_houses';

  /// برايمري داخل كمبوند / شراء / محل تجاري — ليه حالة حقول خاصة بيه.
  bool get isPrimaryInsideCompoundPurchasingCommercialStores =>
      configKey == 'primary_inside_compound_purchasing_commercial_stores';

  /// برايمري داخل كمبوند / شراء / ستديو — ليه حالة حقول خاصة بيه.
  bool get isPrimaryInsideCompoundPurchasingStudios =>
      configKey == 'primary_inside_compound_purchasing_studios';

  /// شراء بيع خارج كمبوند / شراء / روف — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingRoofs =>
      configKey == 'purchase_sell_outside_compound_purchasing_roofs';

  /// شراء بيع خارج كمبوند / شراء / عمارة سكنية — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingResidentialBuildings =>
      configKey == 'purchase_sell_outside_compound_purchasing_residential_buildings';

  /// شراء بيع خارج كمبوند / شراء / مخزن او ارض مخزن — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingWarehouseLands =>
      configKey == 'purchase_sell_outside_compound_purchasing_warehouse_lands';

  /// شراء بيع خارج كمبوند / شراء / مصنع او ارض مصنع — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingFactoryLands =>
      configKey == 'purchase_sell_outside_compound_purchasing_factory_lands';

  /// شراء بيع خارج كمبوند / شراء / اراضي ادارية تجارية — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingCommercialAdministrativeLands =>
      configKey == 'purchase_sell_outside_compound_purchasing_commercial_administrative_lands';

  /// شراء بيع خارج كمبوند / شراء / فيلا — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingVillas =>
      configKey == 'purchase_sell_outside_compound_purchasing_villas';

  /// شراء بيع خارج كمبوند / شراء / محل تجاري — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingCommercialStores =>
      configKey == 'purchase_sell_outside_compound_purchasing_commercial_stores';

  /// شراء بيع خارج كمبوند / شراء / شقة — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingApartments =>
      configKey == 'purchase_sell_outside_compound_purchasing_apartments';

  /// شراء بيع خارج كمبوند / شراء / شاليه مصيفي — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingChalets =>
      configKey == 'purchase_sell_outside_compound_purchasing_chalets';

  /// شراء بيع خارج كمبوند / شراء / دوبلكس — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingDuplexes =>
      configKey == 'purchase_sell_outside_compound_purchasing_duplexes';

  /// شراء بيع خارج كمبوند / شراء / بنت هاوس — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingPenthouses =>
      configKey == 'purchase_sell_outside_compound_purchasing_penthouses';

  /// شراء بيع خارج كمبوند / شراء / ستديو — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingStudios =>
      configKey == 'purchase_sell_outside_compound_purchasing_studios';

  /// شراء بيع خارج كمبوند / شراء / بيزمنت — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingBasements =>
      configKey == 'purchase_sell_outside_compound_purchasing_basements';

  /// شراء بيع خارج كمبوند / شراء / وحدة إدارية — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingAdministrativeUnits =>
      configKey == 'purchase_sell_outside_compound_purchasing_administrative_units';

  /// شراء بيع خارج كمبوند / شراء / عيادة طبية — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingMedicalClinics =>
      configKey == 'purchase_sell_outside_compound_purchasing_medical_clinics';

  /// شراء بيع خارج كمبوند / شراء / صيدلية — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingPharmacies =>
      configKey == 'purchase_sell_outside_compound_purchasing_pharmacies';

  /// شراء بيع خارج كمبوند / شراء / ارض سكنية — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingResidentialLands =>
      configKey == 'purchase_sell_outside_compound_purchasing_residential_lands';

  /// شراء بيع خارج كمبوند / شراء / مبنى إداري تجاري — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingCommercialAdministrativeBuildings =>
      configKey == 'purchase_sell_outside_compound_purchasing_commercial_administrative_buildings';

  /// شراء بيع خارج كمبوند / شراء / فيلا مصيفية — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundPurchasingVacationVilla =>
      configKey == 'purchase_sell_outside_compound_purchasing_vacation_villa';

  /// شراء بيع خارج كمبوند / بيع / شقة — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundSellApartments =>
      configKey == 'purchase_sell_outside_compound_sell_apartments';

  /// شراء بيع خارج كمبوند / بيع / دوبلكس — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundSellDuplexes =>
      configKey == 'purchase_sell_outside_compound_sell_duplexes';

  /// شراء بيع خارج كمبوند / بيع / بنت هاوس — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundSellPenthouses =>
      configKey == 'purchase_sell_outside_compound_sell_penthouses';

  /// شراء بيع خارج كمبوند / بيع / روف — ليه حالة حقول خاصة بيه.
  bool get isOutsideCompoundSellRoofs =>
      configKey == 'purchase_sell_outside_compound_sell_roofs';

  /// ريسيل داخل كمبوند / بيع / شقة — ليه حالة حقول خاصة بيه.
  bool get isResaleInsideCompoundSellApartments =>
      configKey == 'resale_inside_compound_sell_apartments';

  /// ريسيل داخل الكمبوند / بيع / صيدلية — حالة خاصة معتمدة.
  bool get isResaleInsideCompoundSellPharmacies =>
      configKey == 'resale_inside_compound_sell_pharmacies';

  /// ريسيل داخل الكمبوند / بيع / شاليه مصيفي — حالة خاصة معتمدة.
  bool get isResaleInsideCompoundSellChalets =>
      configKey == 'resale_inside_compound_sell_chalets';

  /// إيجارات داخل كمبوند / تأجير / ستديو — ليه حالة حقول خاصة بيه.
  bool get isRentOutInsideCompoundStudios =>
      configKey == 'rentals_inside_compound_rent_out_studios';

  /// إيجارات داخل كمبوند / تأجير / وحدة إدارية — ليه حالة حقول خاصة بيه.
  bool get isRentOutInsideCompoundAdministrativeUnits =>
      configKey == 'rentals_inside_compound_rent_out_administrative_units';

  /// إيجارات داخل كمبوند / استئجار / وحدة إدارية — ليه حالة حقول خاصة بيه.
  bool get isRentInInsideCompoundAdministrativeUnits =>
      configKey == 'rentals_inside_compound_rent_in_administrative_units';

  /// «قيمة التأمين» بتظهر تحت «التأمين المطلوب» بس لما يختار «مبلغ ثابت»،
  /// ومبتظهرش مع «شهر» أو «شهرين». الشرط ده خاص بمفاتيح «تأجير / وحدة فندقية»
  /// (داخل وخارج كمبوند) و«تأجير داخل كمبوند / ستديو ووحدة إدارية» بس، وباقي المفاتيح
  /// الحقل فيها ظاهر زي ما هو.
  bool get shouldShowRequiredInsuranceValue {
    if (!isRentOutInsideCompoundHotels &&
        !isRentOutOutsideCompoundHotels &&
        !isRentOutInsideCompoundStudios &&
        !isRentOutInsideCompoundAdministrativeUnits) {
      return true;
    }
    return getFormValueString('requiredInsurance') == 'fixed_amount';
  }

  /// حقول بيانات الوحدة اللي بتتخطى في التحقق.
  /// في المفاتيح المعتمدة (وحدة فندقية: استئجار وتأجير داخل كمبوند، واستئجار
  /// وتأجير خارج كمبوند — وكذلك ريسيل داخل كمبوند / شراء وبيع / شقة، وبرايمري
  /// داخل كمبوند / شراء / شقة، وتأجير داخل كمبوند / ستديو) الحقول دي
  /// إجبارية بالحالة المعتمدة، فمبتتخطاش. باقي المفاتيح سلوكها زي ما هو.
  Set<String> get _hiddenUnitFieldsForValidation {
    if (isRentInInsideCompoundHotels ||
        isRentOutInsideCompoundHotels ||
        isRentOutOutsideCompoundHotels ||
        isRentInOutsideCompoundHotels ||
        isResaleInsideCompoundPurchasingApartments ||
        isResaleInsideCompoundSellApartments ||
        isPrimaryInsideCompoundPurchasingApartments ||
        isPrimaryInsideCompoundPurchasingStandaloneVillas ||
        isPrimaryInsideCompoundPurchasingMedicalClinics ||
        isPrimaryInsideCompoundPurchasingCommercialAdminBuildings ||
        isPrimaryInsideCompoundPurchasingIVilla ||
        isPrimaryInsideCompoundPurchasingDuplexes ||
        isPrimaryInsideCompoundPurchasingPenthouses ||
        isPrimaryInsideCompoundPurchasingPharmacies ||
        isPrimaryInsideCompoundPurchasingChalets ||
        isPrimaryInsideCompoundPurchasingTownHouses ||
        isPrimaryInsideCompoundPurchasingCommercialStores ||
        isPrimaryInsideCompoundPurchasingStudios ||
        isOutsideCompoundPurchasingRoofs ||
        isOutsideCompoundPurchasingResidentialBuildings ||
        isOutsideCompoundPurchasingWarehouseLands ||
        isOutsideCompoundPurchasingFactoryLands ||
        isOutsideCompoundPurchasingCommercialAdministrativeLands ||
        isOutsideCompoundPurchasingVillas ||
        isOutsideCompoundPurchasingCommercialStores ||
        isOutsideCompoundPurchasingApartments ||
        isOutsideCompoundPurchasingChalets ||
        isOutsideCompoundPurchasingDuplexes ||
        isOutsideCompoundPurchasingPenthouses ||
        isOutsideCompoundPurchasingStudios ||
        isOutsideCompoundPurchasingBasements ||
        isOutsideCompoundPurchasingAdministrativeUnits ||
        isOutsideCompoundPurchasingMedicalClinics ||
        isOutsideCompoundPurchasingPharmacies ||
        isOutsideCompoundPurchasingResidentialLands ||
        isOutsideCompoundPurchasingCommercialAdministrativeBuildings ||
        isOutsideCompoundPurchasingVacationVilla ||
        isOutsideCompoundSellApartments ||
        isOutsideCompoundSellDuplexes ||
        isOutsideCompoundSellPenthouses ||
        isOutsideCompoundSellRoofs ||
        isResaleInsideCompoundSellPharmacies ||
        isResaleInsideCompoundSellChalets ||
        isRentOutInsideCompoundStudios ||
        isRentOutInsideCompoundAdministrativeUnits ||
        isRentInInsideCompoundAdministrativeUnits) {
      return <String>{};
    }
    return shouldShowHotelUnitFields ? <String>{} : _insideCompoundApartmentHotelFields.toSet();
  }

  bool get isSubUnitTypeEnabled {
    if (!isInsideCompoundApartments) return true;
    final step3 = configFactory.getInputsForKey(configKey, 3);
    final required = step3.where((i) => i.required && i.name != 'subUnitType');
    for (final input in required) {
      final v = getFormValueString(input.name);
      if (v == null || v.trim().isEmpty) return false;
    }
    return true;
  }

  // Conditional display helpers
  bool get shouldShowDeliveryDate => getFormValueString('deliveryStatus') == 'under_construction';
  bool get shouldShowFloorNumber => getFormValueString('floor') == 'repeated';
  bool get shouldShowCashPrice {
    final paymentMethod = getFormValueString('paymentMethod');
    return paymentMethod == 'cash' || paymentMethod == 'all_of_the_above_are_suitable';
  }
  bool get shouldShowInstallmentPrice {
    final paymentMethod = getFormValueString('paymentMethod');
    return paymentMethod == 'installment' || paymentMethod == 'all_of_the_above_are_suitable';
  }

  /// سعر الكاش/التقسيط بيظهر حسب نظام السداد، والحقل المخفي مينفعش يوقف الخطوة.
  bool _isHiddenPriceField(String name) =>
      (name == 'cashPrice' && !shouldShowCashPrice) ||
      (name == 'installmentPrice' && !shouldShowInstallmentPrice);

  bool get isUserClient => false; // Will be set from user role

  // ========================================================================
  // Location
  // ========================================================================
  List<Cities> citiesList = [];
  List<Areas> areasList = [];
  List<SubArea> subAreasList = [];

  Cities? selectedCityObj;
  Areas? selectedAreaObj;
  SubArea? selectedSubAreaObj;

  String? get selectedCity => selectedCityObj?.nameEn;
  String? get selectedArea => selectedAreaObj?.nameEn;
  String? get selectedSubArea => selectedSubAreaObj?.nameEn;
  int? get selectedCityId => selectedCityObj?.id;
  int? get selectedAreaId => selectedAreaObj?.id;
  int? get selectedSubAreaId => selectedSubAreaObj?.id;

  Future<void> getCities() async {
    emit(GetCitiesLoadingState());
    var result = await createRequestRepo!.getAllCities();
    return result.fold(
      (failure) => emit(GetCitiesErrorState(failure.errMessage)),
      (data) { citiesList = data.data ?? []; emit(GetCitiesSuccessState()); },
    );
  }

  Future<void> getAreas({required int cityId}) async {
    emit(GetAreasLoadingState());
    selectedAreaObj = null;
    selectedSubAreaObj = null;
    isSubAreaOther = false;
    otherSubAreaCon.clear();
    areasList = [];
    subAreasList = [];
    formValues.remove('areaId');
    formValues.remove('subAreaId');
    var result = await createRequestRepo!.getAreas(cityId: cityId);
    return result.fold(
      (failure) => emit(GetAreasErrorState(failure.errMessage)),
      (data) { areasList = data.data ?? []; emit(GetAreasSuccessState()); },
    );
  }

  Future<void> getSubAreas({required int areaId}) async {
    emit(GetSubAreasLoadingState());
    selectedSubAreaObj = null;
    isSubAreaOther = false;
    otherSubAreaCon.clear();
    subAreasList = [];
    formValues.remove('subAreaId');
    var result = await createRequestRepo!.getSubAreas(areaId: areaId);
    return result.fold(
      (failure) => emit(GetSubAreasErrorState(failure.errMessage)),
      (data) { subAreasList = data.data ?? []; emit(GetSubAreasSuccessState()); },
    );
  }

  void selectCity(Cities city) {
    selectedCityObj = city;
    setFormValue('cityId', city.id);
    emit(SelectCityState());
  }
  void selectArea(Areas area) {
    selectedAreaObj = area;
    setFormValue('areaId', area.id);
    emit(SelectAreaState());
  }
  void selectSubArea(SubArea subArea) {
    selectedSubAreaObj = subArea;
    isSubAreaOther = false;
    otherSubAreaCon.clear();
    setFormValue('subAreaId', subArea.id);
    emit(SelectSubAreaState());
  }

  // Legacy selection methods
  void selectPaymentSystem(String? v) { selectedPaymentSystem = v; setFormValue('paymentMethod', v); emit(SelectPaymentSystemState()); }
  void selectTheUnitView(String? v) { selectedTheUnitView = v; setFormValue('unitView', v); emit(SelectTheUnitViewState()); }
  void selectFinishingCondition(String? v) { selectedFinishingCondition = v; setFormValue('finishingStatus', v); emit(SelectFinishingConditionState()); }
  void selectDeliveryStatus(String? v) { selectedDeliveryStatus = v; setFormValue('deliveryStatus', v); emit(SelectDeliveryStatusState()); }
  void selectOtherLuxuries(String? v) { selectedOtherLuxuries = v; setFormValue('otherAccessories', v); emit(SelectOtherLuxuriesState()); }
  void selectFloor(String? v) { selectedFloor = v; setFormValue('floor', v); emit(SelectFloorState()); }

  // ========================================================================
  // Step validation & navigation
  // ========================================================================
  void handleStepOne(BuildContext context) {
    if (selectedSpecializationValue == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(LangKeys.youMustChooseFieldOfSpecialization.tr())));
    } else if (selectedDealTypeValue == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(LangKeys.youMustChooseFieldOfDealType.tr())));
    } else if (selectedUnitTypeValue == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(LangKeys.youMustChooseFieldOfUnitType.tr())));
    } else {
      moveNextStep(currentStepNumber + 1);
    }
  }

  void handleNextSteps(BuildContext context) {
    // Sync all controller values to formValues
    for (final entry in controllers.entries) {
      if (entry.value.text.isNotEmpty) {
        formValues[entry.key] = entry.value.text;
      }
    }

    if (!validateCurrentStep()) return;

    final total = totalSteps;
    if (currentStepNumber < total) {
      moveNextStep(currentStepNumber + 1);
    } else {
      submitCreateRequest(context);
    }
  }

  // ========================================================================
  // Submit
  // ========================================================================
  /// بيمنع إنشاء طلبين لو المستخدم ضغط «إرسل طلبك» مرتين بسرعة.
  bool isSubmitting = false;

  Future<void> submitCreateRequest(BuildContext context) async {
    if (isSubmitting) return;
    isSubmitting = true;
    emit(CreateRequestLoadingState());

    final userId = CacheHelper.getData(key: "userId");
    if (userId == null) {
      isSubmitting = false;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Please login first")));
      emit(CreateRequestErrorState("User not logged in"));
      return;
    }

    // Sync controller values
    for (final entry in controllers.entries) {
      if (entry.value.text.isNotEmpty) {
        formValues[entry.key] = entry.value.text;
      }
    }

    final formData = FormData();

    // Step 1: top-level fields
    formData.fields.add(MapEntry('userId', userId.toString()));
    formData.fields.add(MapEntry('specializationScope', selectedSpecializationValue ?? ''));
    formData.fields.add(MapEntry('type', selectedDealTypeValue ?? ''));
    formData.fields.add(MapEntry('unitType', selectedUnitTypeValue ?? ''));
    formData.fields.add(MapEntry('projectType', 'residential'));

    // Location: nested structure
    if (selectedCityId != null) {
      formData.fields.add(MapEntry('locations[0][city]', selectedCityId.toString()));
    }
    if (selectedAreaId != null) {
      formData.fields.add(MapEntry('locations[0][areas][0][id]', selectedAreaId.toString()));
    }
    if (selectedSubAreaId != null) {
      formData.fields.add(MapEntry('locations[0][areas][0][subAreas][0]', selectedSubAreaId.toString()));
    }

    // otherSubArea top-level
    if (isSubAreaOther && otherSubAreaCon.text.isNotEmpty) {
      formData.fields.add(MapEntry('otherSubArea', otherSubAreaCon.text));
    }

    // Step 2 extra fields (compoundName, detailedAddress, addressLink, etc.)
    // السيرفر بيستنى بيانات الموقع النصّية جوه attributes (مثال: attributes.detailedAddress)،
    // وبنبعتها كمان top-level للتوافق مع النسخ القديمة من الـ API.
    void addTopLevel(String key, String? value) {
      if (value != null && value.isNotEmpty) {
        formData.fields.add(MapEntry(key, value));
        formData.fields.add(MapEntry('attributes[$key]', value));
      }
    }

    addTopLevel('compoundName', getFormValueString('compoundName'));
    // طلبات الشراء مش بتتبعت فيها العنوان التفصيلي ولا رابط الموقع.
    if (!isPurchaseRequest) {
      addTopLevel('detailedAddress', getFormValueString('detailedAddress'));
      addTopLevel('addressLink', getFormValueString('addressLink'));
    }
    addTopLevel('mallName', getFormValueString('mallName'));
    addTopLevel('projectManagement', getFormValueString('projectManagement'));
    addTopLevel('projectConstructor', getFormValueString('projectConstructor'));

    // Attributes helper
    void addAttr(String key, String? value) {
      if (value != null && value.isNotEmpty) {
        formData.fields.add(MapEntry('attributes[$key]', value));
      }
    }

    void addAttrBool(String key, bool value) {
      formData.fields.add(MapEntry('attributes[$key]', value ? '1' : '0'));
    }

    void addAttrArray(String key, List<String> values) {
      for (int i = 0; i < values.length; i++) {
        if (values[i].isNotEmpty) {
          formData.fields.add(MapEntry('attributes[$key][$i]', values[i]));
        }
      }
    }

    // Step 3: Unit info
    addAttr('unitAreaMin', getFormValueString('unitAreaMin') ?? unitAreaMinCon.text);
    addAttr('unitAreaMax', getFormValueString('unitAreaMax') ?? unitAreaMaxCon.text);
    addAttr('floor', selectedFloor ?? getFormValueString('floor'));
    addAttr('floorNumber', getFormValueString('floorNumber'));
    addAttr('unitNumber', getFormValueString('unitNumber'));
    addAttr('buildingNumber', getFormValueString('buildingNumber'));
    addAttr('unitArea', getFormValueString('unitArea'));
    addAttr('rooms', getFormValueString('rooms') ?? numberOfRoomsCon.text);
    addAttr('bathRooms', getFormValueString('bathRooms') ?? bathroomsCon.text);
    addAttr('subUnitType', getFormValueString('subUnitType'));
    addAttr('unitView', selectedTheUnitView ?? getFormValueString('unitView'));
    addAttr('finishingStatus', selectedFinishingCondition ?? getFormValueString('finishingStatus'));
    addAttr('deliveryStatus', selectedDeliveryStatus ?? getFormValueString('deliveryStatus'));
    addAttr('deliveryDate', getFormValueString('deliveryDate'));
    addAttr('financialStatus', getFormValueString('financialStatus'));
    addAttr('legalStatus', getFormValueString('legalStatus'));
    addAttr('notes', getFormValueString('notes') ?? notesCon.text);
    addAttr('numberOfFloors', getFormValueString('numberOfFloors'));
    addAttr('gardenArea', getFormValueString('gardenArea'));
    addAttr('buildingAreaMin', getFormValueString('buildingAreaMin'));
    addAttr('buildingAreaMax', getFormValueString('buildingAreaMax'));
    addAttr('groundAreaMin', getFormValueString('groundAreaMin'));
    addAttr('groundAreaMax', getFormValueString('groundAreaMax'));
    addAttr('groundArea', getFormValueString('groundArea'));
    addAttr('buildingArea', getFormValueString('buildingArea'));
    addAttr('landArea', getFormValueString('landArea'));
    addAttr('terraceArea', getFormValueString('terraceArea'));
    addAttr('unitLayoutStatus', getFormValueString('unitLayoutStatus'));
    addAttr('rentDateMin', getFormValueString('rentDateMin'));
    addAttr('rentDateMax', getFormValueString('rentDateMax'));
    addAttr('unitFacing', getFormValueString('unitFacing'));
    addAttr('unitStatus', getFormValueString('unitStatus'));
    addAttr('buildingLayoutStatus', getFormValueString('buildingLayoutStatus'));
    addAttr('unitDesign', getFormValueString('unitDesign'));
    addAttr('activity', getFormValueString('activity'));
    addAttr('shopActivity', getFormValueString('shopActivity'));
    addAttr('fitOutCondition', getFormValueString('fitOutCondition'));
    addAttr('unitDescription', getFormValueString('unitDescription'));
    addAttr('buildingLicense', getFormValueString('buildingLicense'));
    addAttr('buildingDeadline', getFormValueString('buildingDeadline'));
    addAttr('groundDescription', getFormValueString('groundDescription'));
    addAttr('groundStatus', getFormValueString('groundStatus'));
    addAttr('villageName', getFormValueString('villageName'));

    // areaSuggestions boolean
    addAttrBool('areaSuggestions', areaSuggestions);

    // otherAccessories multi-select array
    final accessories = getFormValueList('otherAccessories');
    if (selectedOtherLuxuries != null && selectedOtherLuxuries!.isNotEmpty) {
      if (!accessories.contains(selectedOtherLuxuries)) {
        accessories.add(selectedOtherLuxuries!);
      }
    }
    addAttrArray('otherAccessories', accessories);

    // Furnishing (rental)
    addAttr('furnishingStatus', getFormValueString('furnishingStatus'));

    // Step 5: Financial
    addAttr('paymentMethod', selectedPaymentSystem ?? getFormValueString('paymentMethod'));
    addAttr('averageUnitPriceMin', getFormValueString('averageUnitPriceMin') ?? priceMinCon.text);
    addAttr('averageUnitPriceMax', getFormValueString('averageUnitPriceMax') ?? priceMaxCon.text);
    addAttr('unitPrice', getFormValueString('unitPrice'));
    addAttr('averageUnitPriceMonthlyMin', getFormValueString('averageUnitPriceMonthlyMin'));
    addAttr('averageUnitPriceMonthlyMax', getFormValueString('averageUnitPriceMonthlyMax'));
    addAttr('averageUnitPriceDailyMin', getFormValueString('averageUnitPriceDailyMin'));
    addAttr('averageUnitPriceDailyMax', getFormValueString('averageUnitPriceDailyMax'));
    addAttr('unitPriceMonthly', getFormValueString('unitPriceMonthly'));
    addAttr('unitPriceDaily', getFormValueString('unitPriceDaily'));
    addAttrBool('unitPriceSuggestions', requestPriceQuotes || isChecked('unitPriceSuggestions'));
    addAttrBool('unitPriceMonthlySuggestions',
        isChecked('unitPriceMonthlySuggestions') || isChecked('averageUnitPriceMonthlySuggestions'));
    addAttrBool('unitPriceDailySuggestions',
        isChecked('unitPriceDailySuggestions') || isChecked('averageUnitPriceDailySuggestions'));
    addAttr('rentRecurrence', getFormValueString('rentRecurrence'));
    addAttr('monthlyRentMin', getFormValueString('monthlyRentMin'));
    addAttr('monthlyRentMax', getFormValueString('monthlyRentMax'));
    addAttr('rentDuration', getFormValueString('rentDuration'));
    addAttr('requiredInsurance', getFormValueString('requiredInsurance'));
    addAttr('requiredInsuranceValue', getFormValueString('requiredInsuranceValue'));

    // Cash/installment price
    final paymentMethod = getFormValueString('paymentMethod');
    if (paymentMethod == 'cash' || paymentMethod == 'all_of_the_above_are_suitable') {
      addAttr('cashPrice', getFormValueString('cashPrice'));
    }
    if (paymentMethod == 'installment' || paymentMethod == 'all_of_the_above_are_suitable') {
      addAttr('installmentPrice', getFormValueString('installmentPrice'));
    }

    // «الأوفر المطلوب» — بيتبعت لما الحقل موجود في الحالة ومتملّي.
    addAttr('requestedOver', getFormValueString('requestedOver'));

    // otherExpenses multi-select (rental)
    final expenses = getFormValueList('otherExpenses');
    addAttrArray('otherExpenses', expenses);

    // Files
    try {
    if (mainImage != null) {
      formData.files.add(MapEntry('attributes[mainImage]', await MultipartFile.fromFile(mainImage!.path, filename: 'main_image.jpg')));
    }
    if (galleryImages.isNotEmpty) {
      for (int i = 0; i < galleryImages.length; i++) {
        formData.files.add(MapEntry('attributes[galleryImages][$i]', await MultipartFile.fromFile(galleryImages[i].path, filename: 'gallery_$i.jpg')));
      }
    }
    if (unitInMasterPlanImage != null) {
      formData.files.add(MapEntry('attributes[unitInMasterPlanImage]', await MultipartFile.fromFile(unitInMasterPlanImage!.path, filename: 'unit_in_master_plan.jpg')));
    }
    if (video != null) {
      formData.files.add(MapEntry('attributes[video][0]', await MultipartFile.fromFile(video!.path, filename: 'video.mp4')));
    }

    logSuccess("FormData prepared for submission");
    } catch (e) {
      // أي مشكلة في قراءة الملفات المرفقة: رسالة واضحة والفورم زي ما هو.
      isSubmitting = false;
      emit(CreateRequestErrorState(e.toString()));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      return;
    }

    final result = await createRequestRepo!.createRequest(formData);
    return result.fold(
      (failure) {
        // الفورم بيفضل زي ما هو عشان المستخدم يعيد المحاولة من غير ما يكتب تاني.
        isSubmitting = false;
        emit(CreateRequestErrorState(failure.errMessage));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.errMessage)));
      },
      (data) {
        final requestId = data['data']?['id'] ?? data['id'];
        if (requestId != null) {
          emit(CreateRequestSuccessState(requestId));
          context.pushNamed(Routes.assignToBrokerView, arguments: {'requestId': requestId});
        } else {
          isSubmitting = false;
          emit(CreateRequestErrorState('Failed to get request ID'));
        }
      },
    );
  }
}
