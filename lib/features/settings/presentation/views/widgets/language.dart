import 'package:easy_deal/core/shared_cubits/lang_cubit/lang_cubit.dart';
import 'package:easy_deal/main_imports.dart';
import 'package:easy_localization/easy_localization.dart';

import 'language_selection_bottom_sheet.dart';

class Language  extends StatelessWidget {
  const Language ({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, Locale>(
     builder: (context, currentLocale){
       return Column(
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [
           Text(
             LangKeys.language.tr(),
             style: AppStyles.black16SemiBold,
           ),
           Gap(12.h),
           InkWell(
             onTap: (){
               showLanguageBottomSheet(context, currentLocale);
             },
             child: Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Row(
                   children: [
                     SvgPicture.asset(SvgImages.lang),
                     Gap(8.w),
                     Text(LangKeys.language.tr(), style: AppStyles.black12Medium),
                   ],
                 ),
                 Row(
                   children: [
                     Text(context.isArabic ? 'العربية' : 'English', style: AppStyles.gray14Medium),
                     Gap(8.w),
                     // الـ `colorFilter` مش زيادة: كل ملف سهم جواه لون
                     // مكتوب بالثابت (الأيمن أسود والأيسر أزرق البراند
                     // القديم #0C3BB6)، فمن غيره كان السهم بيغيّر لونه مع
                     // اللغة — ولسه بيستخدم لون قديم مش موجود في الثيم.
                     SvgPicture.asset(
                       context.isArabic ? SvgImages.arrow : SvgImages.arrowLeft,
                       colorFilter: const ColorFilter.mode(
                         AppColors.black,
                         BlendMode.srcIn,
                       ),
                     ),
                   ],
                 ),
               ],
             ),
           ),
         ],
       );
     },
    );
  }
}
