import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';
import 'replies_widget.dart';
import 'reply_units_filters.dart';
import 'reply_units_table.dart';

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
  int? get _requestId => _cubit.requestDetailsModel?.data?.id;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_cubit.sentResponsesList.isEmpty) _fetch();
    });
  }

  void _fetch() {
    if (_requestId != null) _cubit.getSentResponses(requestId: _requestId!);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestDetailsCubit, RequestDetailsStates>(
      builder: (context, state) {
        final cubit = _cubit;

        if (state is GetSentResponsesLoadingState && !cubit.hasAnyPending) {
          return const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Center(child: CustomLoading()),
          );
        }
        if (state is GetSentResponsesErrorState && !cubit.hasAnyPending) {
          return ReplyErrorRetry(message: state.error, onRetry: _fetch);
        }
        if (!cubit.hasAnyPending) {
          return ReplyUnitsNotice(
            title: LangKeys.noPendingRepliesAvailable.tr(),
            message: LangKeys.noPendingRepliesMessage.tr(),
          );
        }

        final rows = cubit.filteredPendingRows;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReplyUnitsFilters(
              source: cubit.pendingSource,
              compound: cubit.pendingCompound,
              onSourceChanged: (s) => cubit.setPendingFilters(source: s),
              onCompoundChanged: (c) => cubit.setPendingFilters(compound: c),
            ),
            if (rows.isEmpty)
              ReplyUnitsNotice(title: LangKeys.noRepliesForFilter.tr())
            else ...[
              ReplyUnitsTable(
                rows: rows,
                columns: cubit.pendingColumns,
                cellVisible: cubit.canSeePendingCell,
                leading: [
                  ReplyExtraColumn(
                    title: LangKeys.ownerName.tr(),
                    cell: (_, row) => ReplyTextCell(
                      _orDash(cubit.pendingSenderFor(row.unit).name),
                      bold: true,
                    ),
                  ),
                  ReplyExtraColumn(
                    title: LangKeys.ownerPhone.tr(),
                    cell: (_, row) => ReplyTextCell(
                        _orDash(cubit.pendingSenderFor(row.unit).phone)),
                  ),
                ],
              ),
              if (cubit.sentResponsesHasMore)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Center(
                    child: cubit.isLoadingMoreSentResponses
                        ? const CustomLoading()
                        : OutlinedButton(
                            onPressed: () => cubit.loadMoreSentResponses(
                                requestId: _requestId!),
                            child: Text(LangKeys.loadMore.tr()),
                          ),
                  ),
                ),
            ],
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  static String _orDash(String? v) =>
      (v == null || v.trim().isEmpty) ? '-' : v;
}
