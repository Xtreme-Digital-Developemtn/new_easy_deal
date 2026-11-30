import 'package:easy_deal/features/user_guide/data/models/guide_video_model.dart';
import 'package:easy_deal/main_imports.dart';
import 'package:easy_localization/easy_localization.dart';

import 'guide_video_card.dart';

class UserGuideViewBody extends StatelessWidget {
  const UserGuideViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.all(20.r),
      itemCount: kGuideVideos.length + 1,
      separatorBuilder: (context, index) => Gap(12.h),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Text(
            LangKeys.userGuideIntro.tr(),
            style: AppStyles.primary16SemiBold,
          );
        }
        final videoIndex = index - 1;
        return GuideVideoCard(
          video: kGuideVideos[videoIndex],
          index: videoIndex,
        );
      },
    );
  }
}
