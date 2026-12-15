import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/utils/app_consts/session_cache.dart';
import '../../../../../core/utils/contact_launcher.dart';
import '../../../../../main_imports.dart';
import '../../config/request_details_style.dart';
import '../../view_model/request_details_cubit.dart';
import 'reply_table_cells.dart';

/// اتصال وواتساب للوسيط اللي بعت الرد. أيقونة المحادثة مش موجودة لأن شاشة
/// الشات في التطبيق مبتستقبلش مستخدم تفتح معاه.
class ReplyContactCell extends StatelessWidget {
  const ReplyContactCell({super.key, required this.phone});

  final String? phone;

  @override
  Widget build(BuildContext context) {
    if (!ContactLauncher.hasPhone(phone)) return const ReplyTextCell.empty();
    return Row(
      children: [
        IconButton(
          tooltip: LangKeys.call.tr(),
          icon: const Icon(Icons.call, color: Color(0xff3E97FF), size: 20),
          onPressed: () => ContactLauncher.call(context, phone),
        ),
        IconButton(
          tooltip: LangKeys.whatsapp.tr(),
          icon: const Icon(Icons.chat, color: Color(0xff25D366), size: 20),
          onPressed: () => ContactLauncher.whatsApp(context, phone),
        ),
      ],
    );
  }
}

/// زرار "تم التعامل"
class ReplyDealCell extends StatelessWidget {
  const ReplyDealCell({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xff50CD89),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      onPressed: onTap,
      child: Text(
        LangKeys.replyDealButton.tr(),
        style: const TextStyle(fontSize: 12),
      ),
    ),
  );
}

/// قائمة خيارات الرد: إرسال كرد / إنشاء طلب / أرشفة
class ReplyOperationsMenu extends StatelessWidget {
  const ReplyOperationsMenu({super.key, required this.row});

  final ReplyUnitRow row;

  /// نفس "إرسال كرد" في بيانات الوسيط: الوحدة تتبعت كرد على طلب تاني
  void _sendAsReply(BuildContext context, int unitId) {
    context.pushNamed(
      Routes.sendReplyView,
      arguments: {
        'unitIds': <int>[unitId],
        'brokerId': SessionCache.brokerId ?? 0,
        'senderId': SessionCache.userId ?? 0,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RequestDetailsCubit>();
    final unitId = row.unitId;
    final replyId = row.reply?.id;

    return PopupMenuButton<VoidCallback>(
      icon: const Icon(Icons.more_horiz, color: RequestDetailsColors.navy),
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        if (unitId != null) ...[
          PopupMenuItem(
            value: () => _sendAsReply(context, unitId),
            child: Text(LangKeys.replySendAsReply.tr()),
          ),
          PopupMenuItem(
            value: () => cubit.makeRequestFromUnit(unitId),
            child: Text(LangKeys.replyMakeRequest.tr()),
          ),
        ],
        if (replyId != null)
          PopupMenuItem(
            value: () => cubit.archiveReply(replyId),
            child: Text(LangKeys.replyArchive.tr()),
          ),
      ],
    );
  }
}

/// زرار "رد" تحت الجدول. بيتقفل بعد نجاح الرد.
class ReplyActionButton extends StatelessWidget {
  const ReplyActionButton({
    super.key,
    required this.disabled,
    required this.loading,
    required this.onPressed,
  });

  final bool disabled;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: RequestDetailsColors.navy,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
        ),
        onPressed: disabled || loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(LangKeys.replyButton.tr()),
      ),
    ),
  );
}
