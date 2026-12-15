import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../config/request_details_style.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';
import 'history_tile.dart';
import 'tab_status_views.dart';

/// تاب "السجل" — نفس request-history في الويب:
/// - أحداث الإسناد مخفية عن الوسيط اللي مش صاحب الطلب (في الكيوبت).
/// - شريط "عدد الردود" للوسيط بس ولو العدد أكبر من صفر.
/// - السجل الفاضي: "لا يوجد سجل متاح".
class RequestHistoryWidget extends StatefulWidget {
  const RequestHistoryWidget({super.key});

  @override
  State<RequestHistoryWidget> createState() => _RequestHistoryWidgetState();
}

class _RequestHistoryWidgetState extends State<RequestHistoryWidget> {
  RequestDetailsCubit get _cubit => context.read<RequestDetailsCubit>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_cubit.requestHistory == null) _fetch();
    });
  }

  void _fetch() {
    final requestId = _cubit.requestDetailsModel?.data?.id;
    if (requestId != null) _cubit.getRequestHistory(requestId: requestId);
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
        final cubit = _cubit;

        if (cubit.isLoadingHistory) return const TabLoading();
        if (cubit.requestHistory == null) {
          return state is GetRequestHistoryErrorState
              ? TabErrorRetry(message: state.error, onRetry: _fetch)
              : const TabLoading();
        }

        final items = cubit.visibleHistory;
        final repliesCount = cubit.historyRepliesCount;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (cubit.isBroker && repliesCount > 0)
              _RepliesCountBanner(count: repliesCount),
            if (items.isEmpty) const _EmptyHistory(),
            for (final item in items) HistoryTile(item: item),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Text(
          LangKeys.noHistoryAvailable.tr(),
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: RequestDetailsColors.muted,
          ),
        ),
      ),
    );
  }
}

class _RepliesCountBanner extends StatelessWidget {
  const _RepliesCountBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final args = {'count': '$count'};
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
                  LangKeys.historyRepliesCount.tr(namedArgs: args),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  LangKeys.historyRepliesCountHint.tr(namedArgs: args),
                  style: const TextStyle(
                    fontSize: 12,
                    color: RequestDetailsColors.muted,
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
