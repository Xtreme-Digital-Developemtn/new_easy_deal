import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../data/models/request_history_model.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';

/// تاب "السجل" — نفس request-history في الويب:
/// - أحداث الإسناد مخفية عن الوسيط اللي مش صاحب الطلب (في الكيوبت).
/// - كل نوع حدث ليه لون: إنشاء أحمر، إسناد أزرق، تحديث حالة أصفر، رد أخضر.
/// - شريط "عدد الردود" للوسيط بس ولو العدد أكبر من صفر.
/// - السجل الفاضي: "لا يوجد سجل متاح".
class RequestHistoryWidget extends StatefulWidget {
  const RequestHistoryWidget({super.key});

  @override
  State<RequestHistoryWidget> createState() => _RequestHistoryWidgetState();
}

class _RequestHistoryWidgetState extends State<RequestHistoryWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchIfNeeded());
  }

  void _fetchIfNeeded({bool force = false}) {
    final cubit = context.read<RequestDetailsCubit>();
    final requestId = cubit.requestDetailsModel?.data?.id;
    if (requestId == null) return;
    if (!force && cubit.requestHistory != null) return;
    cubit.getRequestHistory(requestId: requestId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestDetailsCubit, RequestDetailsStates>(
      buildWhen: (_, curr) =>
          curr is GetRequestHistoryLoadingState ||
          curr is GetRequestHistorySuccessState ||
          curr is GetRequestHistoryErrorState ||
          curr is GetRequestDetailsSuccessState,
      builder: (context, state) {
        final cubit = context.read<RequestDetailsCubit>();

        if (cubit.isLoadingHistory || (cubit.requestHistory == null &&
            state is! GetRequestHistoryErrorState)) {
          return const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Center(child: CustomLoading()),
          );
        }

        if (state is GetRequestHistoryErrorState &&
            cubit.requestHistory == null) {
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => _fetchIfNeeded(force: true),
                    child: Text(LangKeys.retry.tr()),
                  ),
                ],
              ),
            ),
          );
        }

        final items = cubit.visibleHistory;
        final repliesCount = cubit.historyRepliesCount;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (cubit.isBroker && repliesCount > 0)
              _RepliesCountBanner(count: repliesCount),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    LangKeys.noHistoryAvailable.tr(),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xff666666),
                    ),
                  ),
                ),
              )
            else
              for (final item in items) _HistoryTile(item: item),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}

class _RepliesCountBanner extends StatelessWidget {
  const _RepliesCountBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F4FD),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF1E88E5)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LangKeys.historyRepliesCount
                      .tr(namedArgs: {'count': '$count'}),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  LangKeys.historyRepliesCountHint
                      .tr(namedArgs: {'count': '$count'}),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xff666666),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.item});

  final RequestHistoryItem item;

  /// لون كل نوع حدث زي الويب: إنشاء أحمر، إسناد أزرق، تحديث حالة أصفر، رد أخضر
  static Color _color(String? status) {
    switch (status) {
      case 'Create':
        return const Color(0xFFF1416C);
      case 'Assign':
        return const Color(0xFF3E97FF);
      case 'Update_status':
        return const Color(0xFFF6C000);
      case 'Reply':
        return const Color(0xFF50CD89);
      default:
        return const Color(0xFF99A1B7);
    }
  }

  static String? _statusLabel(String? status) {
    switch (status) {
      case 'Create':
        return LangKeys.historyEventCreate.tr();
      case 'Assign':
        return LangKeys.historyEventAssign.tr();
      case 'Update_status':
        return LangKeys.historyEventUpdateStatus.tr();
      case 'Reply':
        return LangKeys.historyEventReply.tr();
      default:
        return status;
    }
  }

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
    if (!context.isArabic) return raw;
    return _arDescriptions[raw] ?? raw;
  }

  String? _date(BuildContext context) {
    final raw = item.createdAt;
    if (raw == null || raw.trim().isEmpty) return null;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return DateFormat.yMMMMEEEEd(context.locale.languageCode)
        .format(parsed.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final color = _color(item.status);
    final label = _statusLabel(item.status);
    final date = _date(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: color,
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
                      color: Color(0xff888888),
                    ),
                  ),
              ],
            ),
          ),
          if (label != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
