import 'package:easy_deal/core/utils/contact_launcher.dart';
import 'package:easy_deal/features/request_details/presentation/view_model/request_details_cubit.dart';
import 'package:easy_deal/features/requests/presentation/views/widgets/date_and_type.dart';
import 'package:easy_deal/features/requests/presentation/views/widgets/range_and_id.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import 'address.dart';
import 'name_and_status.dart';

enum _RequestMenuAction {
  view,
  sendToBrokers,
  receivedReplies,
  sentReplies,
  whatsApp,
}

class RequestListItemCard extends StatelessWidget {
  const RequestListItemCard({
    super.key,
    required this.title,
    required this.statusColor,
    required this.status,
    // required this.date,
    required this.type,
    required this.address,
    required this.range,
    required this.id,
    this.assignedToLabel,
    this.assignedBrokerSenderId,
    this.onReturn,
    this.onAssignBrokerTap,
    this.showReceivedReplies = true,
    this.showSentReplies = true,
    this.phone,
  });
  final String title;
  final Color statusColor;
  final String status;
  final String type;
  final String address;
  final String range;
  final int id;
  final String? assignedToLabel;

  /// senderId بتاع صف الإسناد (المستلمة/المسندة) لصلاحية البيانات الحساسة
  final dynamic assignedBrokerSenderId;

  /// بيتنده بعد الرجوع من شاشة التفاصيل **بس** لو حصل تغيير جوه التفاصيل
  /// (تحديث حالة / حفظ في الوحدات المباشرة). زرار الرجوع العادي مبيعملش
  /// refresh عشان الليستة متفضلش تعيد تحميل نفسها من الأول كل مرة.
  final VoidCallback? onReturn;

  /// إرسال لوسطاء — null يعني الأكشن مش متاح للطلب ده.
  final Future<void> Function()? onAssignBrokerTap;

  /// ظهور اختصارات تابات الردود (نفس شروط ظهور التابات في التفاصيل).
  final bool showReceivedReplies;
  final bool showSentReplies;

  /// رقم تليفون صاحب الطلب للواتساب.
  final String? phone;
  // final DateTime date;

  /// بيفتح تفاصيل الطلب، ولو فيه [tab] بيفتح على التاب ده على طول.
  Future<void> _openDetails(BuildContext context,
      [RequestDetailsTab? tab]) async {
    final changed = await context.pushNamed(
      Routes.requestDetailsView,
      arguments: {
        "requestId": id,
        "assignedBrokerSenderId": assignedBrokerSenderId,
        if (tab != null) "initialTab": tab,
      },
    );
    if (!context.mounted) return;
    // شاشة التفاصيل بترجّع `true` بس لو ات عمل أكشن غيّر الطلب
    if (changed == true) onReturn?.call();
  }

  void _onMenuSelected(BuildContext context, _RequestMenuAction action) {
    switch (action) {
      case _RequestMenuAction.view:
        _openDetails(context);
      case _RequestMenuAction.sendToBrokers:
        onAssignBrokerTap?.call();
      case _RequestMenuAction.receivedReplies:
        _openDetails(context, RequestDetailsTab.replies);
      case _RequestMenuAction.sentReplies:
        _openDetails(context, RequestDetailsTab.pendingReplies);
      case _RequestMenuAction.whatsApp:
        ContactLauncher.whatsApp(context, phone);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        InkWell(
          onTap: () => _openDetails(context),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10.r,
                  offset: Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: Color.fromRGBO(213, 224, 252, 1),
                width: 1.w,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  // مساحة للـ popup على الشمال عشان م يغطيش العنوان
                  padding: EdgeInsets.only(left: 40.r),
                  child: NameAndStatus(
                    title: title,
                    statusColor: statusColor,
                    status: status,
                  ),
                ),
                Gap(12.h),
                DateAndType(
                  // date: date,
                  type: type,),
                Gap(12.h),
                Address(address: address,),
                Gap(12.h),
                RangeAndID(range: range, id: id),
                if (assignedToLabel != null && assignedToLabel!.isNotEmpty) ...[
                  Gap(8.h),
                  Text(
                    '${LangKeys.assignedToBroker.tr()}: $assignedToLabel',
                    style: AppStyles.gray12Medium,
                  ),
                ],
              ],
            ),
          ),
        ),
        Positioned(
          top: 12.r,
          left: 12.r,
          child: _buildActionsMenu(context),
        ),
      ],
    );
  }

  Widget _buildActionsMenu(BuildContext context) {
    final hasPhone = ContactLauncher.hasPhone(phone);
    return PopupMenuButton<_RequestMenuAction>(
      tooltip: LangKeys.actions.tr(),
      color: AppColors.white,
      surfaceTintColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      icon: Icon(Icons.more_vert, color: AppColors.primaryDark, size: 20.sp),
      onSelected: (action) => _onMenuSelected(context, action),
      itemBuilder: (menuContext) => [
        // 1. عرض: يفتح صفحة التفاصيل
        _menuItem(
          value: _RequestMenuAction.view,
          icon: _icon(Icons.visibility_outlined),
          label: LangKeys.viewDetails.tr(),
        ),
        // 2. إرسال لوسطاء
        if (onAssignBrokerTap != null)
          _menuItem(
            value: _RequestMenuAction.sendToBrokers,
            icon: _icon(Icons.send_outlined),
            label: LangKeys.sendToBrokers.tr(),
          ),
        // 3. الردود المستلمة: التفاصيل على تاب الردود المستلمة
        if (showReceivedReplies)
          _menuItem(
            value: _RequestMenuAction.receivedReplies,
            icon: _icon(Icons.move_to_inbox_outlined),
            label: LangKeys.tabReceivedReplies.tr(),
          ),
        // 4. الردود المرسلة: التفاصيل على تاب الردود المرسلة
        if (showSentReplies)
          _menuItem(
            value: _RequestMenuAction.sentReplies,
            icon: _icon(Icons.outbox_outlined),
            label: LangKeys.tabSentReplies.tr(),
          ),
        // 5. واتساب على رقم تليفون صاحب الطلب
        if (hasPhone)
          _menuItem(
            value: _RequestMenuAction.whatsApp,
            icon: SvgPicture.asset(
              SvgImages.whatsapp,
              width: 18.sp,
              height: 18.sp,
            ),
            label: LangKeys.whatsapp.tr(),
          ),
      ],
    );
  }

  Widget _icon(IconData data) =>
      Icon(data, size: 18.sp, color: AppColors.primaryDark);

  PopupMenuEntry<_RequestMenuAction> _menuItem({
    required _RequestMenuAction value,
    required Widget icon,
    required String label,
  }) {
    return PopupMenuItem<_RequestMenuAction>(
      value: value,
      child: Row(
        children: [
          icon,
          Gap(8.w),
          Expanded(
            child: Text(label, style: AppStyles.primary14Medium),
          ),
        ],
      ),
    );
  }
}
