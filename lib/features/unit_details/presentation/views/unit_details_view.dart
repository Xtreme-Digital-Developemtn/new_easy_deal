import 'package:easy_localization/easy_localization.dart';
import 'package:easy_deal/core/shared_widgets/error_ui.dart';
import 'package:easy_deal/features/add_property/data/config/ap_options.dart';
import 'package:easy_deal/features/unit_details/presentation/views/widgets/consultation.dart';
import 'package:easy_deal/features/unit_details/presentation/view_model/unit_details_cubit.dart';
import 'package:easy_deal/features/unit_details/presentation/view_model/unit_details_states.dart';
import 'package:easy_deal/features/unit_details/presentation/views/widgets/bottom_navigation_bar_widget.dart';
import 'package:easy_deal/features/unit_details/presentation/views/widgets/unit_broker_info.dart';
import 'package:easy_deal/features/unit_details/presentation/views/widgets/unit_features.dart';
import 'package:easy_deal/features/unit_details/presentation/views/widgets/unit_image_type_location.dart';
import 'package:easy_deal/features/unit_details/presentation/views/widgets/unit_information.dart';
import 'package:easy_deal/features/unit_details/presentation/views/widgets/unit_location.dart';
import 'package:easy_deal/features/unit_details/presentation/views/widgets/unit_price_status_indoor.dart';
import 'package:easy_deal/main_imports.dart';

class UnitDetailsView extends StatelessWidget {
  const UnitDetailsView({super.key, required this.unitId, this.gallery});

  final dynamic unitId;
  final List<dynamic>? gallery;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GlobalAppBar(title: LangKeys.unitDetails),
      body: BlocBuilder<UnitDetailsCubit, UnitDetailsStates>(
        buildWhen: (previous, current) {
          return current is GetUnitDetailsSuccessState ||
              current is GetUnitDetailsErrorState ||
              current is GetUnitDetailsLoadingState;
        },
        builder: (context, state) {
          var unitDetailsCubit = context.read<UnitDetailsCubit>();
          return Padding(
            padding: EdgeInsets.only(top: 20.h, right: 20.w, left: 20.w),
            child: state is GetUnitDetailsLoadingState
                ? CustomLoading()
                : state is GetUnitDetailsErrorState
                ? ErrorWidgetUi(
                    onRetry: () {
                      unitDetailsCubit.getUnitDetails(unitId: unitId);
                    },
                  )
                : unitDetailsCubit.unitDetailsModel == null
                ? CustomLoading()
                : ListView(
                    children: [
                      UnitImageTypeLocation(
                        gallery: gallery ?? unitDetailsCubit.unitDetailsModel?.data?.gallery,
                        rawData: unitDetailsCubit.unitDetailsModel?.data?.raw,
                        diagram: unitDetailsCubit.unitDetailsModel?.data?.diagram?.toString(),
                        apartment:
                            unitDetailsCubit.unitDetailsModel?.data?.type ==
                                    null
                                ? null
                                : ApOptions.label(
                                    unitDetailsCubit.unitDetailsModel?.data?.type,
                                    context.isArabic,
                                  ),
                        city: context.isArabic
                            ? unitDetailsCubit
                                  .unitDetailsModel?.data?.city?.nameAr
                            : unitDetailsCubit
                                  .unitDetailsModel?.data?.city?.nameEn,
                        area: context.isArabic
                            ? unitDetailsCubit
                                  .unitDetailsModel?.data?.area?.nameAr
                            : unitDetailsCubit
                                  .unitDetailsModel?.data?.area?.nameEn,
                        subArea: context.isArabic
                            ? unitDetailsCubit
                                  .unitDetailsModel?.data?.subArea?.nameAr
                            : unitDetailsCubit
                                  .unitDetailsModel?.data?.subArea?.nameEn,
                        otherSubAreas: unitDetailsCubit
                            .unitDetailsModel?.data?.otherSubAreas,
                      ),
                      Gap(12.h),
                      Builder(
                        builder: (context) {
                          final data = unitDetailsCubit.unitDetailsModel?.data;
                          final isArabic = context.isArabic;
                          final operation = data?.unitOperation == null
                              ? ''
                              : ApOptions.label(data!.unitOperation, isArabic);
                          final title = (data?.projectName?.toString().trim().isNotEmpty == true)
                              ? data!.projectName.toString()
                              : (data?.developerName?.toString().trim().isNotEmpty == true
                                  ? data!.developerName.toString()
                                  : (data?.type == null
                                      ? ''
                                      : ApOptions.label(data!.type, isArabic)));
                          final heading = [
                            if (operation.trim().isNotEmpty) '($operation)',
                            if (title.trim().isNotEmpty) title.trim(),
                          ].join(' ');
                          final ref = data?.referenceCode ??
                              data?.raw?['referenceCode'] ??
                              data?.raw?['reference_code'] ??
                              data?.modelCode ??
                              data?.modelId ??
                              data?.id;
                          if (heading.trim().isEmpty && ref == null) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: EdgeInsets.only(bottom: 8.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (heading.trim().isNotEmpty)
                                  Text(
                                    heading,
                                    style: AppStyles.black16SemiBold.copyWith(fontSize: 18.sp),
                                  ),
                                if (ref != null)
                                  Padding(
                                    padding: EdgeInsets.only(top: 4.h),
                                    child: Text(
                                      '${LangKeys.referenceNumber.tr()}: $ref',
                                      style: AppStyles.gray12Medium,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                      Builder(
                        builder: (context) {
                          final rawStatus = unitDetailsCubit
                              .unitDetailsModel?.data?.status
                              ?.toString()
                              .trim();
                          return UnitPriceStatusIndoor(
                            // سعر واحد بس: كاش ← تقسيط ← يومي ← شهري
                            price: unitDetailsCubit.headerPrice?.value
                                ?.toString(),
                            priceSuffix: unitDetailsCubit
                                .headerPrice?.suffixKey
                                ?.tr(),
                            type: ApOptions.label(
                              unitDetailsCubit.unitDetailsModel?.data?.type,
                              context.isArabic,
                            ),
                            // كل الحالات تتترجم (مباع / مؤجر / محجوز / متاح)،
                            // ولو مفيش حالة تظهر «لا يوجد» مش «متاح».
                            status: rawStatus == null || rawStatus.isEmpty
                                ? null
                                : ApOptions.label(rawStatus, context.isArabic),
                            rawStatus: rawStatus,
                          );
                        },
                      ),
                      Gap(24.h),
                      // كارت الناشر: من الإعلان اللي المستخدم فتحه
                      UnitBrokerInfo(
                        brokerName: unitDetailsCubit.publisherName,
                        brokerImage: unitDetailsCubit.publisherImage,
                        title: unitDetailsCubit.publisherTitleKey.tr(),
                      ),
                      Gap(24.h),
                      UnitInformation(
                        data: unitDetailsCubit.unitDetailsModel?.data?.raw,
                      ),
                      Gap(24.h),
                      UnitFeatures(
                        otherAccessories: (unitDetailsCubit
                                    .unitDetailsModel?.data?.otherAccessories
                                as List?)
                            ?.map(
                              (e) => ApOptions.label(
                                e?.toString(),
                                context.isArabic,
                              ),
                            )
                            .toList(),
                      ),
                      Gap(24.h),
                      Builder(
                        builder: (context) {
                          // الوصف من الإعلان المفتوح مش من أول إعلان
                          // لو الوصف فاضي بيظهر "لا يوجد وصف" بدل ما القسم يختفي
                          final desc = unitDetailsCubit.description ??
                              LangKeys.noDescriptionAvailable.tr();
                          return Container(
                            padding: EdgeInsets.all(12.r),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12.r),
                              color: AppColors.gray1,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(LangKeys.description.tr(),
                                    style: AppStyles.blueDark14Bold),
                                Gap(16.h),
                                Text(desc),
                              ],
                            ),
                          );
                        },
                      ),
                      Gap(24.h),
                      UnitLocation(
                        location: unitDetailsCubit
                            .unitDetailsModel?.data?.location
                            ?.toString(),
                        title: context.isArabic
                            ? unitDetailsCubit
                                  .unitDetailsModel?.data?.city?.nameAr
                            : unitDetailsCubit
                                  .unitDetailsModel?.data?.city?.nameEn,
                      ),
                      Gap(24.h),
                      Builder(
                        builder: (context) {
                          // الاسم والتليفون من الإعلان المفتوح
                          return ConsultationView(
                            brokerPhone: unitDetailsCubit.contactPhone,
                            brokerName: unitDetailsCubit.publisherName,
                          );
                        },
                      ),
                      // مسافة أخيرة عشان آخر قسم ما يلزقش في الشريط السفلي
                      Gap(24.h),
                    ],
                  ),
          );
        },
      ),
      bottomNavigationBar: BlocBuilder<UnitDetailsCubit, UnitDetailsStates>(
        builder: (context, state) {
          final cubit = context.read<UnitDetailsCubit>();
          // زراير الاتصال والواتساب بيظهروا بس لو contactPhone رجّعت قيمة
          if (cubit.unitDetailsModel?.data == null || cubit.contactPhone.isEmpty) {
            return const SizedBox.shrink();
          }
          return UnitBottomNavigationBarWidget(phone: cubit.contactPhone);
        },
      ),
    );
  }
}