import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../data/config/localized_name.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';
import 'reply_table_cells.dart';
import 'reply_units_table.dart';
import 'tab_status_views.dart';

/// تاب "الردود المعلقة" (request-pending-replies في الويب):
/// `GET unit/list-sent-unit-requests`. أول عمودين اسم وتليفون المرسل بقواعد
/// ReplyUnitsLogic.pendingSender، وبعض الخانات بتظهر "-" لو الوحدة مش بتاعتك.
class SentRepliesWidget extends StatefulWidget {
  const SentRepliesWidget({super.key});

  @override
  State<SentRepliesWidget> createState() => _SentRepliesWidgetState();
}

class _SentRepliesWidgetState extends State<SentRepliesWidget> {
  RequestDetailsCubit get _cubit => context.read<RequestDetailsCubit>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_cubit.hasAnyPending) _fetch();
    });
  }

  void _fetch() {
    final requestId = _cubit.requestDetailsModel?.data?.id;
    if (requestId != null) _cubit.getSentResponses(requestId: requestId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestDetailsCubit, RequestDetailsStates>(
      builder: (context, state) {
        final cubit = _cubit;

        if (!cubit.hasAnyPending) {
          if (state is GetSentResponsesLoadingState) return const TabLoading();
          if (state is GetSentResponsesErrorState) {
            return TabErrorRetry(message: state.error, onRetry: _fetch);
          }
          return TabNotice(
            title: LangKeys.noPendingRepliesAvailable.tr(),
            message: LangKeys.noPendingRepliesMessage.tr(),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTable(cubit),
            if (cubit.isLoadingMoreSentResponses) const TabLoading.nextPage(),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Widget _buildTable(RequestDetailsCubit cubit) {
    return ReplyUnitsTable(
      rows: cubit.pendingRows,
      columns: cubit.pendingColumns,
      cellVisible: cubit.canSeePendingCell,
      // الملاحظات بتتفتح كاملة في ديالوج
      expandableTextKeys: const {'notes'},
      leading: [
        ReplyExtraColumn(
          title: LangKeys.clientName.tr(),
          width: 140,
          cell: (_, row) => ReplyChipCell(
            orDash(cubit.pendingSenderFor(row.unit).name),
            columnIndex: 0,
          ),
        ),
        ReplyExtraColumn(
          title: LangKeys.telephoneNumber.tr(),
          width: 140,
          cell: (_, row) =>
              ReplyChipCell(orDash(_phoneFor(row.unit)), columnIndex: 1),
        ),
      ],
    );
  }

  /// أول رقم متاح: رقم العميل الراجع من الـ API (ownerPhone)، وبعده رقم
  /// الوسيط (broker.phone ثم broker_user_phone)
  static String? _phoneFor(Map<String, dynamic> unit) {
    final broker = unit['broker'];
    return LocalizedName.text(unit['ownerPhone']) ??
        LocalizedName.text(broker is Map ? broker['phone'] : null) ??
        LocalizedName.text(unit['broker_user_phone']);
  }
}
