import 'package:easy_deal/features/request_details/data/config/media_item.dart';
import 'package:easy_deal/main_imports.dart';

/// صورة الناشر واسمه واللقب تحت الاسم
class BrokerNameImageRateSelling extends StatelessWidget {
  const BrokerNameImageRateSelling({
    super.key,
    required this.brokerName,
    required this.brokerImage,
    this.title,
  });

  final String? brokerName;

  /// `null` = صورة افتراضية
  final String? brokerImage;

  /// اللقب تحت الاسم (مستشار عقاري أول / مطور عقاري / عميل)
  final String? title;

  @override
  Widget build(BuildContext context) {
    final image = brokerImage == null ? null : MediaItem.resolveUrl(brokerImage!);
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(2.r),
          width: 85.w,
          height: 85.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.white,
          ),
          child: Container(
            height: 80.h,
            width: 80.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.w),
            ),
            child: ClipOval(
              child: image == null
                  ? Container(
                      color: AppColors.gray1,
                      child: Icon(
                        Icons.person,
                        size: 44.r,
                        color: AppColors.gray,
                      ),
                    )
                  : CustomNetWorkImage(
                      imageUrl: image,
                      height: 80.h,
                      width: 80.w,
                      fit: BoxFit.cover,
                      raduis: 0,
                    ),
            ),
          ),
        ),
        Gap(12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (brokerName != null)
                Text(brokerName!, style: AppStyles.blueDark16Bold),
              if (title != null) ...[
                Gap(4.h),
                Text(title!, style: AppStyles.gray12Medium),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

