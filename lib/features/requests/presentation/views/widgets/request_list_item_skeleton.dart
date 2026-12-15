import '../../../../../main_imports.dart';

class RequestListItemSkeleton extends StatelessWidget {
  const RequestListItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade300),
      ),
      padding: EdgeInsets.all(12.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // العنوان
          _SkeletonBar(width: double.infinity, bottom: 8.h),
          // الحالة والتاريخ
          Row(
            children: [
              _SkeletonBar(width: 80.w),
              const Spacer(),
              _SkeletonBar(width: 60.w),
            ],
          ),
          Gap(12.h),
          // النوع
          _SkeletonBar(width: 120.w, bottom: 8.h),
          // العنوان التفصيلي
          _SkeletonBar(width: double.infinity, bottom: 8.h),
          // النطاق
          _SkeletonBar(width: 150.w),
        ],
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.width, this.bottom = 0});

  final double width;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 20.h,
      color: Colors.grey.shade300,
      margin: EdgeInsets.only(bottom: bottom),
    );
  }
}
