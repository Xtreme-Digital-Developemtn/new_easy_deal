import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import 'requests_filter.dart';

class RequestsCount extends StatelessWidget {
  const RequestsCount({
    super.key,
    required this.count,
    required this.onFilterApplied,
    this.currentFilters,
  });

  final int count;
  final void Function(RequestsFilterResult?) onFilterApplied;
  final RequestsFilterResult? currentFilters;

  bool get _hasFilters => currentFilters?.hasFilters == true;

  Future<void> _openFilters(BuildContext context) async {
    final result = await showRequestsFilterSheet(context, currentFilters);
    // null يعني الشيت اتقفل بالسحب أو بالضغط برّه، فالفلاتر المطبّقة تفضل زي
    // ما هي. غير كده يعني المستخدم ضغط «تطبيق» أو «إعادة تعيين» فعلًا.
    if (result == null) return;
    onFilterApplied(result.hasFilters ? result : null);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(LangKeys.requests.tr(), style: AppStyles.primary16SemiBold),
            Gap(12.w),
            Text(
              '$count ${LangKeys.request.tr()}',
              style: AppStyles.gray14Medium,
            ),
          ],
        ),
        IconButton(
          onPressed: () => _openFilters(context),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.filter_list,
                color: _hasFilters ? AppColors.primaryDark : Colors.grey,
                size: 24.sp,
              ),
              if (_hasFilters)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
