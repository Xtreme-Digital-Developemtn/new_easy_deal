import 'dart:io';
import 'package:easy_deal/features/create_request/data/stepper_config/input_config_model.dart';
import 'package:easy_deal/features/create_request/data/stepper_config/stepper_constants.dart';
import 'package:easy_deal/features/create_request/presentation/view_model/create_request_cubit.dart';
import 'package:easy_deal/features/create_request/presentation/view_model/create_request_states.dart';
import 'package:easy_deal/main_imports.dart';
import 'package:easy_localization/easy_localization.dart';

/// بيسمح بأرقام فقط (مع فاصلة عشرية واحدة اختيارية) — الحروف مش بتتكتب أصلًا.
final _numericInputFormatter = TextInputFormatter.withFunction((oldValue, newValue) {
  final text = newValue.text;
  if (text.isEmpty) return newValue;
  return RegExp(r'^\d*\.?\d*$').hasMatch(text) ? newValue : oldValue;
});

class DynamicFormField extends StatefulWidget {
  final InputConfig config;

  const DynamicFormField({super.key, required this.config});

  @override
  State<DynamicFormField> createState() => _DynamicFormFieldState();
}

class _DynamicFormFieldState extends State<DynamicFormField> {
  bool _touched = false;
  bool _open = false;
  bool _multiOpen = false;
  final TextEditingController _searchCon = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCon.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CreateRequestCubit, CreateRequestStates>(
      builder: (context, state) {
        final cubit = context.read<CreateRequestCubit>();
        if (!_isVisible(cubit)) return SizedBox.shrink();
        return _buildField(context, cubit);
      },
    );
  }

  bool _isVisible(CreateRequestCubit cubit) {
    if (!widget.config.isVisible()) return false;
    switch (widget.config.name) {
      case 'cashPrice':
        return cubit.shouldShowCashPrice;
      case 'installmentPrice':
        return cubit.shouldShowInstallmentPrice;
      case 'floorNumber':
        return cubit.shouldShowFloorNumber;
      case 'deliveryDate':
        return cubit.shouldShowDeliveryDate;
      case 'requiredInsuranceValue':
        return cubit.shouldShowRequiredInsuranceValue;
      case 'unitNumber':
      case 'buildingNumber':
      case 'unitArea':
      case 'rooms':
      case 'bathRooms':
      case 'floor':
      case 'unitView':
      case 'finishingStatus':
      case 'furnishingStatus':
      case 'otherAccessories':
      case 'notes':
        return true;
      default:
        return true;
    }
  }

  Widget _buildField(BuildContext context, CreateRequestCubit cubit) {
    final isAreaField = widget.config.name == 'unitAreaMin' || widget.config.name == 'unitAreaMax';
    final otherAreaTouched = isAreaField && (
      (cubit.getFormValueString('unitAreaMin')?.isNotEmpty == true) ||
      (cubit.getFormValueString('unitAreaMax')?.isNotEmpty == true)
    );

    final isPriceField = widget.config.name.contains('averageUnitPrice') && widget.config.name.contains('Min');
    final priceMinKey = widget.config.name;
    final priceMaxKey = priceMinKey.replaceAll('Min', 'Max');
    final otherPriceTouched = isPriceField && (
      (cubit.getFormValueString(priceMinKey)?.isNotEmpty == true) ||
      (cubit.getFormValueString(priceMaxKey)?.isNotEmpty == true)
    );

    final error = (_touched || otherAreaTouched || otherPriceTouched || cubit.validationAttempted) ? cubit.getFieldError(widget.config) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldContent(context, cubit, error),
        if (error != null)
          Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: Text(error, style: TextStyle(color: Colors.red, fontSize: 12.sp)),
          ),
        Gap(12.h),
      ],
    );
  }

  Widget _buildFieldContent(BuildContext context, CreateRequestCubit cubit, String? error) {
    switch (widget.config.type) {
      case InputFieldType.text:
      case InputFieldType.url:
        return _buildTextField(cubit, error, keyboardType: widget.config.type == InputFieldType.url ? TextInputType.url : TextInputType.text);
      case InputFieldType.number:
        return _buildTextField(
          cubit,
          error,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [_numericInputFormatter],
        );
      case InputFieldType.textarea:
        return _buildTextField(cubit, error, maxLines: 4);
      case InputFieldType.date:
        return _buildDateField(context, cubit, error);
      case InputFieldType.select:
        return _buildDropdown(context, cubit, error);
      case InputFieldType.multiSelect:
        return _buildMultiSelect(context, cubit, error);
      case InputFieldType.checkbox:
        return _buildCheckbox(context, cubit);
      case InputFieldType.file:
        return _buildFileField(context, cubit);
    }
  }

  Widget _buildRequiredLabel(String label) {
    if (widget.config.required) {
      return Text.rich(
        TextSpan(
          text: label.tr(),
          style: AppStyles.black14SemiBold,
          children: [
            TextSpan(
              text: ' *',
              style: AppStyles.black14SemiBold.copyWith(color: Colors.red),
            ),
          ],
        ),
      );
    }
    return Text(label.tr(), style: AppStyles.black14SemiBold);
  }

  Widget _buildTextField(CreateRequestCubit cubit, String? error,
      {TextInputType? keyboardType,
      int maxLines = 1,
      List<TextInputFormatter>? inputFormatters}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRequiredLabel(widget.config.label),
        Gap(8.h),
        CustomTextFormField(
          controller: cubit.getOrCreateController(widget.config.name),
          hintText: widget.config.label.tr(),
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          // height: 52.h,
          borderRadius: 10.r,
          borderWidth: 1.5,
          borderColor: error != null ? Colors.red : AppColors.blueLight,
          onChanged: (val) {
            cubit.setFormValue(widget.config.name, val);
            if (!_touched) setState(() => _touched = true);
          },
          onTap: () { if (!_touched) setState(() => _touched = true); },
        ),
      ],
    );
  }

  Widget _buildDropdown(BuildContext context, CreateRequestCubit cubit, String? error) {
    final options = widget.config.options ?? const <OptionItem>[];
    final currentValue = cubit.getFormValueString(widget.config.name);
    final hasValue = currentValue != null && currentValue.isNotEmpty;
    final valueMatchesOption = options.any((o) => o.value == currentValue);
    final selectedValue = (hasValue && valueMatchesOption) ? currentValue : null;

    String displayText;
    if (selectedValue != null) {
      final opt = options.firstWhere((o) => o.value == selectedValue);
      displayText = opt.key.tr();
    } else {
      displayText = widget.config.label.tr();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRequiredLabel(widget.config.label),
        Gap(8.h),
        InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Container(
            width: double.infinity,
            height: 52.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(
                color: error != null
                    ? Colors.red
                    : hasValue
                        ? AppColors.primaryDark.withValues(alpha: 0.35)
                        : AppColors.blueLight,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    displayText,
                    style: TextStyle(
                      color: selectedValue != null ? AppColors.black : const Color(0xFF969696),
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  _open ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.primaryDark,
                  size: 24.sp,
                ),
              ],
            ),
          ),
        ),
        if (_open)
          Container(
            margin: EdgeInsets.only(top: 4.h),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(color: AppColors.blueLight, width: 1.5),
              borderRadius: BorderRadius.circular(10.r),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
            ),
            child: Column(
              children: options.map((o) {
                final selected = o.value == selectedValue;
                return InkWell(
                  onTap: () {
                    cubit.setFormValue(widget.config.name, o.value);
                    if (!_touched) _touched = true;
                    setState(() => _open = false);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    color: selected ? AppColors.primaryDark.withValues(alpha: 0.08) : null,
                    child: Text(
                      o.key.tr(),
                      style: AppStyles.black14SemiBold.copyWith(
                        color: selected ? AppColors.primaryDark : AppColors.black,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildMultiSelect(BuildContext context, CreateRequestCubit cubit, String? error) {
    final options = widget.config.options ?? const <OptionItem>[];
    final selectedValues = cubit.getFormValueList(widget.config.name);
    final query = _query.trim().toLowerCase();
    final filtered = query.isEmpty
        ? options
        : options
            .where((o) =>
                o.key.tr().toLowerCase().contains(query) ||
                o.key.toLowerCase().contains(query) ||
                o.value.toLowerCase().contains(query))
            .toList();

    String displayText;
    if (selectedValues.isEmpty) {
      displayText = widget.config.label.tr();
    } else if (selectedValues.length <= 2) {
      displayText = selectedValues
          .map((v) => options
              .firstWhere(
                (o) => o.value == v,
                orElse: () => OptionItem(key: v, value: v),
              )
              .key
              .tr())
          .join('، ');
    } else {
      displayText = '${LangKeys.selectedItemsMulti.tr()}: ${selectedValues.length}';
    }

    void updateSelection(List<String> updated) {
      cubit.setFormValue(widget.config.name, updated);
      if (!_touched) _touched = true;
      setState(() {});
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRequiredLabel(widget.config.label),
        Gap(8.h),
        InkWell(
          onTap: () => setState(() => _multiOpen = !_multiOpen),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(minHeight: 52.h),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(
                color: error != null
                    ? Colors.red
                    : selectedValues.isNotEmpty
                        ? AppColors.primaryDark.withValues(alpha: 0.35)
                        : AppColors.blueLight,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    displayText,
                    style: TextStyle(
                      color: selectedValues.isNotEmpty ? AppColors.black : const Color(0xFF969696),
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  _multiOpen ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.primaryDark,
                  size: 24.sp,
                ),
              ],
            ),
          ),
        ),
        if (_multiOpen)
          Container(
            margin: EdgeInsets.only(top: 4.h),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(color: AppColors.blueLight, width: 1.5),
              borderRadius: BorderRadius.circular(10.r),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // بحث جوه القائمة
                Padding(
                  padding: EdgeInsets.all(8.r),
                  child: CustomTextFormField(
                    controller: _searchCon,
                    hintText: LangKeys.search.tr(),
                    borderRadius: 8.r,
                    borderWidth: 1,
                    height: 10.h,
                    prefixIcon: Icon(Icons.search, size: 20.sp, color: AppColors.primaryDark),
                    onChanged: (val) => setState(() => _query = val),
                  ),
                ),
                // اختر الكل / مسح الكل
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => updateSelection(options.map((o) => o.value).toList()),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 6.h),
                          child: Text(
                            LangKeys.selectAllMulti.tr(),
                            style: AppStyles.black14SemiBold.copyWith(
                              color: AppColors.primaryDark,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      ),
                      Gap(16.w),
                      InkWell(
                        onTap: () => updateSelection(<String>[]),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 6.h),
                          child: Text(
                            LangKeys.clearAll.tr(),
                            style: AppStyles.black14SemiBold.copyWith(
                              color: Colors.red,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: AppColors.blueLight),
                if (filtered.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(LangKeys.noOptionsFound.tr(), style: AppStyles.black14SemiBold),
                        Gap(4.h),
                        Text(
                          LangKeys.tryAdjustingSearch.tr(),
                          style: TextStyle(fontSize: 12.sp, color: AppColors.gray),
                        ),
                      ],
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: 240.h),
                    child: ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children: filtered.map((o) {
                        final isSelected = selectedValues.contains(o.value);
                        return InkWell(
                          onTap: () {
                            final updated = List<String>.from(selectedValues);
                            if (isSelected) {
                              updated.remove(o.value);
                            } else {
                              updated.add(o.value);
                            }
                            updateSelection(updated);
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8.w),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: isSelected,
                                  onChanged: (_) {
                                    final updated = List<String>.from(selectedValues);
                                    if (isSelected) {
                                      updated.remove(o.value);
                                    } else {
                                      updated.add(o.value);
                                    }
                                    updateSelection(updated);
                                  },
                                  activeColor: AppColors.primaryDark,
                                  checkColor: AppColors.white,
                                  visualDensity: VisualDensity.compact,
                                ),
                                Expanded(
                                  child: Text(
                                    o.key.tr(),
                                    style: AppStyles.black14SemiBold.copyWith(
                                      color: isSelected ? AppColors.primaryDark : AppColors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCheckbox(BuildContext context, CreateRequestCubit cubit) {
    final value = cubit.getFormValue(widget.config.name) as bool? ?? false;
    return Column(
      children: [
        CheckboxListTile(
          value: value,
          onChanged: (v) => cubit.setFormValue(widget.config.name, v ?? false),
          activeColor: AppColors.primaryDark,
          checkColor: AppColors.white,
          title: _buildRequiredLabel(widget.config.label),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
        ),
      ],
    );
  }

  Widget _buildDateField(BuildContext context, CreateRequestCubit cubit, String? error) {
    final currentValue = cubit.getFormValueString(widget.config.name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRequiredLabel(widget.config.label),
        Gap(8.h),
        GestureDetector(
          onTap: () async {
            if (!_touched) setState(() => _touched = true);
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);
            final parsedCurrent = currentValue == null ? null : DateTime.tryParse(currentValue);
            final date = await showDatePicker(
              context: context,
              initialDate: (parsedCurrent != null && !parsedCurrent.isBefore(today))
                  ? parsedCurrent
                  : today,
              // التاريخ لازم يكون اليوم أو في المستقبل.
              firstDate: today,
              lastDate: DateTime(2100),
            );
            if (date != null) {
              cubit.setFormValue(widget.config.name, date.toIso8601String().split('T')[0]);
            }
          },
          child: Container(
            width: double.infinity,
            height: 52.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              border: Border.all(
                color: error != null ? Colors.red : currentValue != null ? AppColors.primaryDark.withValues(alpha: 0.35) : AppColors.blueLight,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(10.r),
              color: AppColors.white,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                currentValue ?? widget.config.label.tr(),
                style: TextStyle(
                  color: currentValue != null ? AppColors.black : const Color(0xFF969696),
                  fontSize: 14.sp,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFileField(BuildContext context, CreateRequestCubit cubit) {
    return _buildFileUploadCard(context, cubit);
  }

  String _fileNameOf(File? file) {
    if (file == null) return '';
    return file.path.split(RegExp(r'[\\/]')).last;
  }

  Widget _buildThumbnail(File file) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: Image.file(
        file,
        width: 56.w,
        height: 56.w,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: 56.w,
          height: 56.w,
          color: Colors.grey[200],
          child: Icon(Icons.broken_image_outlined, size: 20, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildFileUploadCard(BuildContext context, CreateRequestCubit cubit) {
    final File? file;
    bool isEmpty;
    VoidCallback? onPick;
    VoidCallback? onClear;

    switch (widget.config.name) {
      case 'mainImage':
        file = cubit.mainImage;
        isEmpty = file == null;
        onPick = () => cubit.pickMainImage(newEmit: UploadMainImageSuccessState());
        onClear = () => cubit.clearMainImage(newEmit: ClearMainImageSuccessState());
        break;
      case 'unitInMasterPlanImage':
        file = cubit.unitInMasterPlanImage;
        isEmpty = file == null;
        onPick = () => cubit.pickUnitInMasterPlanImage(newEmit: UploadUnitInMasterPlanSuccessState());
        onClear = () => cubit.clearUnitInMasterPlanImage(newEmit: ClearUnitInMasterPlanSuccessState());
        break;
      case 'galleryImages':
        isEmpty = cubit.galleryImages.isEmpty;
        onPick = () => cubit.pickGalleryImages(newEmit: UploadGalleryImagesSuccessState());
        onClear = () => cubit.clearGalleryImages(newEmit: ClearGalleryImagesSuccessState());
        file = null;
        break;
      case 'video':
        file = cubit.video;
        isEmpty = file == null;
        onPick = () => cubit.pickVideo(newEmit: UploadVideoSuccessState());
        onClear = () => cubit.clearVideo(newEmit: ClearVideoSuccessState());
        break;
      default:
        return SizedBox.shrink();
    }

    final fileCount = (widget.config.name == 'galleryImages') ? cubit.galleryImages.length : (isEmpty ? 0 : 1);
    final isVideo = widget.config.name == 'video';

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.config.label.tr(),
            style: AppStyles.black14SemiBold,
          ),
          Gap(8.h),
          GestureDetector(
            onTap: onPick,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 28.h, horizontal: 16.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isEmpty ? AppColors.gray : AppColors.primaryDark,
                  width: 2,
                ),
                color: isEmpty ? Colors.grey[50] : Colors.white,
              ),
              child: Center(
                child: Stack(
                  children: [
                    Column(
                      children: [
                        Icon(
                          isEmpty ? Icons.cloud_upload_outlined : Icons.check_circle,
                          size: 40,
                          color: isEmpty ? Colors.grey : AppColors.primaryDark,
                        ),
                        Gap(4.h),
                        Text(
                          isEmpty ? (isVideo ? 'اختر فيديو' : 'اختر صور') : '$fileCount files uploaded successfully',
                          style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                        ),
                        if (!isEmpty) ...[
                          Gap(6.h),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                            decoration: BoxDecoration(color: AppColors.primaryDark, borderRadius: BorderRadius.circular(12)),
                            child: Text('$fileCount files', style: TextStyle(fontSize: 11.sp, color: Colors.white)),
                          ),
                          Gap(8.h),
                          if (widget.config.name == 'galleryImages')
                            Wrap(
                              spacing: 6.w,
                              runSpacing: 6.h,
                              alignment: WrapAlignment.center,
                              children: cubit.galleryImages
                                  .map((img) => _buildThumbnail(img))
                                  .toList(),
                            )
                          else if (isVideo)
                            Text(
                              _fileNameOf(file),
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 11.sp, color: Colors.grey[700]),
                            )
                          else if (file != null)
                            _buildThumbnail(file),
                        ],
                      ],
                    ),
                    if (!isEmpty)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: onClear,
                          child: Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), shape: BoxShape.circle),
                            child: Icon(Icons.close, size: 18, color: Colors.red),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}