import 'package:easy_localization/easy_localization.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../../core/utils/toast/toast.dart';
import '../../../../../main_imports.dart';
import '../../../data/config/request_rules.dart';
import '../../../data/config/request_translations.dart';
import '../../../data/models/all_request_model.dart';
import '../../config/request_status_color.dart';
import '../../view_model/requests_cubit.dart';
import 'request_list_item_card.dart';
import 'request_list_item_skeleton.dart';

class RequestsList extends StatelessWidget {
  const RequestsList({
    super.key,
    required this.controller,
    required this.data,
    required this.isLoading,
    required this.isLoadingMore,
    required this.onRefresh,
    this.receiverNames,
  });

  static const int _skeletonCount = 5;

  final ScrollController controller;
  final List<RequestItem> data;

  /// اسم الوسيط المستلم لكل كارت بنفس الترتيب (تاب «بواسطتي» بس)
  final List<String?>? receiverNames;
  final bool isLoading;
  final bool isLoadingMore;

  /// سحب لتحديث، وكمان بيتنده بعد الرجوع من شاشة تفاصيل الطلب
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Skeletonizer(
        enabled: isLoading,
        child: RefreshIndicator(
          onRefresh: onRefresh,
          color: AppColors.primaryDark,
          child: !isLoading && data.isEmpty
              ? _buildEmptyList()
              : _buildList(context),
        ),
      ),
    );
  }

  /// القايمة الفاضية برضه ListView عشان السحب للتحديث يفضل شغال
  Widget _buildEmptyList() {
    return ListView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: 120.h),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64.sp,
              color: AppColors.grayMedium,
            ),
            Gap(16.h),
            Text(LangKeys.noRequests.tr(), style: AppStyles.gray14Medium),
          ],
        ),
      ],
    );
  }

  Widget _buildList(BuildContext context) {
    final cubit = context.read<RequestsCubit>();
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      controller: controller,
      itemCount: isLoading
          ? _skeletonCount
          : data.length + (isLoadingMore ? 1 : 0),
      separatorBuilder: (context, index) => Gap(12.h),
      itemBuilder: (context, index) {
        if (isLoading) return const RequestListItemSkeleton();
        if (index == data.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CustomLoading()),
          );
        }
        return _buildCard(context, cubit, index);
      },
    );
  }

  Widget _buildCard(BuildContext context, RequestsCubit cubit, int index) {
    final request = data[index];
    final isArabic = context.isArabic;
    // نفس شروط ظهور تابات الردود في تفاصيل الطلب
    final hasReplies = !RequestRules.isSellType(request.type);

    return RequestListItemCard(
      title: RequestTranslations.title(request.type, request.unit, isArabic),
      statusColor: requestStatusColor(request.status),
      status: RequestTranslations.status(request.status, isArabic),
      type: RequestTranslations.type(request.type, isArabic),
      address: request.detailedAddress ?? LangKeys.noAddressFound.tr(),
      range: RequestTranslations.specializationScope(
        request.specializationScope,
        isArabic,
      ),
      id: request.id,
      assignedToLabel: receiverNames?.elementAtOrNull(index),
      assignedBrokerSenderId: cubit.assignedBrokerSenderIdFor(request),
      onReturn: onRefresh,
      onAssignBrokerTap: cubit.canAssignBroker(request)
          ? () => _assignToBrokers(context, request)
          : null,
      showReceivedReplies: hasReplies,
      showSentReplies: cubit.isBroker && hasReplies,
      phone: request.user.phone?.toString(),
    );
  }

  static bool _isFinished(RequestItem request) {
    final status = RequestRules.normalize(request.status);
    return status == 'finished' || status == 'completed';
  }

  /// الطلب المكتمل ممنوع يتبعت لوسطاء: تحذير ومفيش انتقال (نفس سلوك صفحة
  /// التفاصيل).
  Future<void> _assignToBrokers(
    BuildContext context,
    RequestItem request,
  ) async {
    if (_isFinished(request)) {
      Toast.showErrorToast(
        msg: LangKeys.cannotAssignFinishedRequest.tr(),
        context: context,
      );
      return;
    }
    await context.pushNamed(
      Routes.assignToBrokerView,
      arguments: {'requestId': request.id},
    );
    onRefresh();
  }
}
