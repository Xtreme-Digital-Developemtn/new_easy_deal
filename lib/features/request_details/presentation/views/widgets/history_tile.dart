import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../data/models/request_history_model.dart';
import '../../config/request_details_style.dart';

/// حدث واحد في السجل. كل نوع ليه لون زي الويب: إنشاء أحمر، إسناد أزرق،
/// تحديث حالة أصفر، رد أخضر.
class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.item});

  final RequestHistoryItem item;

  Color get _color => switch (item.status) {
    'Create' => const Color(0xFFF1416C),
    'Assign' => const Color(0xFF3E97FF),
    'Update_status' => const Color(0xFFF6C000),
    'Reply' => const Color(0xFF50CD89),
    _ => const Color(0xFF99A1B7),
  };

  String? get _statusLabel => switch (item.status) {
    'Create' => LangKeys.historyEventCreate.tr(),
    'Assign' => LangKeys.historyEventAssign.tr(),
    'Update_status' => LangKeys.historyEventUpdateStatus.tr(),
    'Reply' => LangKeys.historyEventReply.tr(),
    final other => other,
  };

  /// ترجمة الوصف الإنجليزي اللي راجع من السيرفر (نفس قاموس الويب)
  static const _arDescriptions = <String, String>{
    'Create New Request': 'إنشاء طلب جديد',
    'Update Request Status': 'تحديث حالة الطلب',
    'Assign Request to Broker': 'تعيين الطلب للوسيط',
    'Request Assigned To Broker': 'تم تعيين الطلب للوسيط',
    'Reply to Request': 'الرد على الطلب',
    'Archive Request': 'أرشفة الطلب',
    'Finish Request': 'إنهاء الطلب',
    'Start Processing': 'بدء المعالجة',
    'Request Created': 'تم إنشاء الطلب',
    'Status Updated': 'تم تحديث الحالة',
    'Broker Assigned': 'تم تعيين الوسيط',
    'Reply Added': 'تم إضافة رد',
    'Request Archived': 'تم أرشفة الطلب',
    'Request Finished': 'تم إنهاء الطلب',
  };

  String _description(BuildContext context) {
    final raw = item.description?.trim() ?? '';
    return context.isArabic ? _arDescriptions[raw] ?? raw : raw;
  }

  String? _date(BuildContext context) {
    final raw = item.createdAt;
    if (raw == null || raw.trim().isEmpty) return null;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return DateFormat.yMMMMEEEEd(
      context.locale.languageCode,
    ).format(parsed.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final label = _statusLabel;
    final date = _date(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: _color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _description(context),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (date != null)
                  Text(
                    date,
                    style: const TextStyle(
                      fontSize: 12,
                      color: RequestDetailsColors.label,
                    ),
                  ),
              ],
            ),
          ),
          if (label != null) ...[
            const SizedBox(width: 8),
            _buildStatusBadge(label),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
