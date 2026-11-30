import 'package:easy_deal/core/utils/video_launcher.dart';
import 'package:easy_deal/features/user_guide/data/models/guide_video_model.dart';
import 'package:easy_deal/main_imports.dart';
import 'package:easy_localization/easy_localization.dart';

class GuideVideoCard extends StatelessWidget {
  const GuideVideoCard({super.key, required this.video, required this.index});

  final GuideVideoModel video;
  final int index;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: () => VideoLauncher.open(context, video.videoUrl),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color.fromRGBO(213, 224, 252, 1)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 170.h,
                  width: double.infinity,
                  child: CustomNetWorkImage(
                    imageUrl: video.thumbnailUrl ?? '',
                    raduis: 0,
                    fit: BoxFit.cover,
                  ),
                ),
                Container(
                  height: 52.r,
                  width: 52.r,
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: AppColors.white,
                    size: 32.r,
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(12.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${index + 1}. ${video.titleKey.tr()}',
                    style: AppStyles.black16SemiBold,
                  ),
                  Gap(8.h),
                  Row(
                    children: [
                      Icon(
                        Icons.play_circle_outline,
                        size: 18.r,
                        color: AppColors.primaryDark,
                      ),
                      Gap(4.w),
                      Text(
                        LangKeys.watchVideo.tr(),
                        style: AppStyles.primary14Medium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
