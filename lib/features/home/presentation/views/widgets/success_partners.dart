import 'package:easy_deal/main_imports.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../view_model/home_cubit.dart';
import 'success_partner_item.dart';

class SuccessPartners extends StatelessWidget {
  const SuccessPartners({super.key});

  @override
  Widget build(BuildContext context) {
    final partners = context.read<HomeCubit>().successPartnersImages;

    if (partners.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 20.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LangKeys.successPartners.tr(),
            style: AppStyles.black16SemiBold,
          ),
          Gap(8.h),
          SizedBox(
            height: 90.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              itemBuilder: (context, index) {
                return SuccessPartnerItem(image: partners[index]);
              },
              separatorBuilder: (context, index) {
                return Gap(12.w);
              },
              itemCount: partners.length,
            ),
          ),
        ],
      ),
    );
  }
}
