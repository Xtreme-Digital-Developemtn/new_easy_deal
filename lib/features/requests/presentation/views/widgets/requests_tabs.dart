import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/utils/enums.dart';
import '../../../../../main_imports.dart';
import '../../view_model/requests_cubit.dart';

/// تابات الوسيط: بواسطتي / المرسلة / المستلمة، وكل تاب معاه عدد كروته.
class RequestsTabs extends StatelessWidget {
  const RequestsTabs({super.key, required this.cubit});

  final RequestsCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _tab(RequestType.assigned, LangKeys.assigned, cubit.assignedCount),
        Gap(8.w),
        _tab(RequestType.sent, LangKeys.sentRequestsTab, cubit.sentCount),
        Gap(8.w),
        _tab(
          RequestType.received,
          LangKeys.receivedRequestsTab,
          cubit.receivedCount,
        ),
      ],
    );
  }

  Widget _tab(RequestType type, String labelKey, int count) => Expanded(
    child: _TabButton(
      label: labelKey.tr(),
      count: count,
      isActive: cubit.currentType == type,
      onPressed: () => cubit.changeType(type),
    ),
  );
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.count,
    required this.isActive,
    required this.onPressed,
  });

  final String label;
  final int count;
  final bool isActive;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryDark : AppColors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isActive ? AppColors.primaryDark : AppColors.blueLight,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: isActive ? AppColors.white : AppColors.textSecondary,
                ),
              ),
              Gap(6.w),
              _buildCountBadge(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCountBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.white.withValues(alpha: 0.2)
            : AppColors.blueLight,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        count.toString(),
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: isActive ? AppColors.white : AppColors.primaryDark,
        ),
      ),
    );
  }
}
