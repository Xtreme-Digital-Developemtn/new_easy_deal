import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../data/config/reply_table_columns.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';
import 'reply_row_actions.dart';
import 'reply_table_cells.dart';
import 'reply_units_table.dart';
import 'tab_status_views.dart';

/// تاب "الردود" (request-replies في الويب): كل الوحدات اللي اتبعتت كرد على
/// الطلب من غير فلاتر، وأعمدة بتظهر حسب البيانات والدور.
class RepliesWidget extends StatefulWidget {
  const RepliesWidget({super.key});

  @override
  State<RepliesWidget> createState() => _RepliesWidgetState();
}

class _RepliesWidgetState extends State<RepliesWidget> {
  RequestDetailsCubit get _cubit => context.read<RequestDetailsCubit>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_cubit.hasAnyReplies) _fetch();
    });
  }

  void _fetch() {
    final requestId = _cubit.requestDetailsModel?.data?.id;
    if (requestId != null) _cubit.getReplies(requestId: requestId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestDetailsCubit, RequestDetailsStates>(
      builder: (context, state) {
        final cubit = _cubit;

        if (!cubit.hasAnyReplies) {
          if (state is GetRepliesLoadingState) return const TabLoading();
          if (state is GetRepliesErrorState) {
            return TabErrorRetry(message: state.error, onRetry: _fetch);
          }
          return _buildEmptyNotice();
        }

        final rows = cubit.replyRows;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (rows.isEmpty)
              _buildEmptyNotice()
            else ...[
              _buildTable(cubit, rows),
              if (cubit.isLoadingMoreReplies) const TabLoading.nextPage(),
              if (cubit.showReplyButtonInReplies)
                ReplyActionButton(
                  disabled: cubit.isRepliedFromReplies,
                  loading: cubit.isSendingReply,
                  onPressed: () => cubit.sendReply(ReplyTableKind.replies),
                ),
            ],
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Widget _buildEmptyNotice() => TabNotice(
    title: LangKeys.noRepliesAvailable.tr(),
    message: LangKeys.noRepliesMessage.tr(),
  );

  Widget _buildTable(RequestDetailsCubit cubit, List<ReplyUnitRow> rows) {
    const table = ReplyTableKind.replies;
    return ReplyUnitsTable(
      rows: rows,
      columns: cubit.replyColumns,
      selectedIds: cubit.selectedReplyUnitIds,
      allSelected: cubit.isAllSelected(table),
      onToggle: (id, selected) =>
          cubit.toggleUnitSelection(table, id, selected),
      onToggleAll: (selected) => cubit.toggleAllUnits(table, selected),
      leading: [
        ReplyExtraColumn(
          title: LangKeys.brokerName.tr(),
          width: 140,
          cell: (_, row) =>
              ReplyChipCell(orDash(row.reply?.brokerName), columnIndex: 0),
        ),
      ],
      trailing: [
        ReplyExtraColumn(
          title: LangKeys.replyColumnContact.tr(),
          width: 110,
          cell: (_, row) => ReplyContactCell(phone: row.reply?.brokerPhone),
        ),
        if (cubit.showDealColumn)
          ReplyExtraColumn(
            title: LangKeys.replyColumnFinishRequest.tr(),
            cell: (_, row) => ReplyDealCell(
              onTap: () => cubit.finishDeal(replyBrokerId: row.reply?.brokerId),
            ),
          ),
        if (cubit.showOperationsColumn)
          ReplyExtraColumn(
            title: LangKeys.replyColumnOperations.tr(),
            width: 90,
            cell: (_, row) => ReplyOperationsMenu(row: row),
          ),
      ],
    );
  }
}
