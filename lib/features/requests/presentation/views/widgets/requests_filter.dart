import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../data/config/request_translations.dart';

class RequestsFilterResult {
  final String? status;
  final String? type;
  final String? specializationScope;

  const RequestsFilterResult({
    this.status,
    this.type,
    this.specializationScope,
  });

  bool get hasFilters =>
      status != null || type != null || specializationScope != null;

  Map<String, dynamic> toQueryParams() => {
    if (status != null) 'status': status,
    if (type != null) 'type': type,
    if (specializationScope != null) 'specializationScope': specializationScope,
  };
}

/// بيرجّع الفلاتر المختارة، أو نتيجة فاضية لو المستخدم ضغط «إعادة تعيين»،
/// أو `null` لو الشيت اتقفل بالسحب أو بالضغط برّه.
Future<RequestsFilterResult?> showRequestsFilterSheet(
  BuildContext context,
  RequestsFilterResult? currentFilters,
) {
  return showModalBottomSheet<RequestsFilterResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _RequestsFilterSheet(currentFilters: currentFilters),
  );
}

class _RequestsFilterSheet extends StatefulWidget {
  const _RequestsFilterSheet({this.currentFilters});

  final RequestsFilterResult? currentFilters;

  @override
  State<_RequestsFilterSheet> createState() => _RequestsFilterSheetState();
}

class _RequestsFilterSheetState extends State<_RequestsFilterSheet> {
  static const _statusOptions = ['new', 'in_processing', 'finished'];

  static const _typeOptions = ['sell', 'purchasing', 'rent_out', 'rent_in'];

  static const _specializationScopeOptions = [
    'purchase_sell_outside_compound',
    'primary_inside_compound',
    'resale_inside_compound',
    'rentals_outside_compound',
    'rentals_inside_compound',
  ];

  late String? _status = widget.currentFilters?.status;
  late String? _type = widget.currentFilters?.type;
  late String? _scope = widget.currentFilters?.specializationScope;

  void _clearAll() => setState(() {
    _status = null;
    _type = null;
    _scope = null;
  });

  // بنرجّع نتيجة فاضية مش null، عشان الشاشة تفرّق بين «إعادة تعيين» و«الشيت
  // اتقفل بالسحب أو الضغط برّه» (اللي بيرجّع null).
  void _reset() => Navigator.pop(context, const RequestsFilterResult());

  void _apply() => Navigator.pop(
    context,
    RequestsFilterResult(
      status: _status,
      type: _type,
      specializationScope: _scope,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0.r)),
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
                bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHandle(),
                  Gap(20.h),
                  _buildHeader(),
                  Gap(24.h),
                  ..._buildDropdowns(context.isArabic),
                ],
              ),
            ),
          ),
          _buildActions(),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Center(
      child: Container(
        width: 45.w,
        height: 5.h,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(LangKeys.filter.tr(), style: AppStyles.black20Bold),
        if (widget.currentFilters?.hasFilters == true)
          InkWell(
            onTap: _clearAll,
            child: Text(
              LangKeys.clearAll.tr(),
              style: AppStyles.primary14Medium,
            ),
          ),
      ],
    );
  }

  List<Widget> _buildDropdowns(bool isArabic) => [
    _FilterDropdown(
      label: LangKeys.requestStatus.tr(),
      value: _status,
      items: _statusOptions,
      displayFn: (v) => RequestTranslations.status(v, isArabic),
      onChanged: (v) => setState(() => _status = v),
    ),
    Gap(16.h),
    _FilterDropdown(
      label: LangKeys.dealType.tr(),
      value: _type,
      items: _typeOptions,
      displayFn: (v) => RequestTranslations.type(v, isArabic),
      onChanged: (v) => setState(() => _type = v),
    ),
    Gap(16.h),
    _FilterDropdown(
      label: LangKeys.scopeOfSpecialization.tr(),
      value: _scope,
      items: _specializationScopeOptions,
      displayFn: (v) => RequestTranslations.specializationScope(v, isArabic),
      onChanged: (v) => setState(() => _scope = v),
    ),
    Gap(16.h),
  ];

  Widget _buildActions() {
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
                  borderColor: BorderSide(color: AppColors.primaryDark),
                  onPressed: _reset,
                ),
              ),
              Gap(12.w),
              Expanded(
                child: CustomButton(
                  text: LangKeys.apply.tr(),
                  onPressed: _apply,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.displayFn,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final List<String> items;
  final String Function(String) displayFn;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppStyles.black16SemiBold),
            if (value != null) _buildClearButton(),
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
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              hint: Text(
                LangKeys.selectAll.tr(),
                style: AppStyles.black14Medium,
              ),
              items: [
                // عنصر المسح بيظهر بس لما يكون في اختيار، لأن وجوده دايمًا
                // بيخلي DropdownButton يعرضه هو بدل الـ hint في الحالة الفاضية.
                if (value != null)
                  _buildItem(null, LangKeys.clearSelection.tr()),
                for (final item in items) _buildItem(item, displayFn(item)),
              ],
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  DropdownMenuItem<String> _buildItem(String? value, String text) =>
      DropdownMenuItem<String>(
        value: value,
        child: Text(text, style: AppStyles.black14Medium),
      );

  Widget _buildClearButton() {
    return GestureDetector(
      onTap: () => onChanged(null),
      child: Row(
        children: [
          Text(LangKeys.clearSelection.tr(), style: AppStyles.primary14Medium),
          Gap(4.w),
          Icon(Icons.close, size: 16.sp, color: AppColors.primaryDark),
        ],
      ),
    );
  }
}
