import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../data/config/reply_table_columns.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';
import 'reply_row_actions.dart';
import 'reply_units_table.dart';
import 'tab_status_views.dart';

/// تاب "توصيات الوحدات" (request-recommendations في الويب).
/// API: `GET requests/recommend/units/{requestId}/{brokerId}`. الوسيط بيختار
/// وحدات ويرد بيها على الطلب.
class RecommendedWidget extends StatefulWidget {
  const RecommendedWidget({super.key});

  @override
  State<RecommendedWidget> createState() => _RecommendedWidgetState();
}

class _RecommendedWidgetState extends State<RecommendedWidget> {
  RequestDetailsCubit get _cubit => context.read<RequestDetailsCubit>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_cubit.recommendedList.isEmpty) _fetch();
    });
  }

  void _fetch() {
    final requestId = _cubit.requestDetailsModel?.data?.id;
    if (requestId != null) _cubit.getRecommendedUnits(requestId: requestId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestDetailsCubit, RequestDetailsStates>(
      builder: (context, state) {
        final cubit = _cubit;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // الطلب منتهي: رسالة "تم إكمال الطلب"، والجدول يفضل ظاهر لو فيه
            // وحدات
            if (cubit.isFinished)
              TabNotice(
                success: true,
                title: LangKeys.requestCompletedTitle.tr(),
                message: LangKeys.requestCompletedMessage.tr(),
              ),
            ..._buildContent(cubit, state),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  List<Widget> _buildContent(
    RequestDetailsCubit cubit,
    RequestDetailsStates state,
  ) {
    final rows = cubit.recommendedRows;

    if (rows.isEmpty) {
      return [
        if (state is GetRecommendedLoadingState)
          const TabLoading()
        else if (state is GetRecommendedErrorState)
          TabErrorRetry(message: state.error, onRetry: _fetch)
        else if (!cubit.isFinished)
          TabNotice(
            title: LangKeys.noMatchingUnits.tr(),
            message: LangKeys.noRecommendationsMessage.tr(),
          ),
      ];
    }

    const table = ReplyTableKind.recommendations;
    return [
      // من غير سطر الإجمالي: كل التوصيات بتتجاب وتتعرض مرة واحدة
      ReplyUnitsTable(
        rows: rows,
        columns: cubit.recommendedColumns,
        zeroDefaultPriceKeys: ReplyTableColumns.zeroDefaultPriceKeys,
        selectedIds: cubit.selectedRecommendedUnitIds,
        allSelected: cubit.isAllSelected(table),
        onToggle: (id, selected) =>
            cubit.toggleUnitSelection(table, id, selected),
        onToggleAll: (selected) => cubit.toggleAllUnits(table, selected),
      ),
      if (cubit.isLoadingMoreRecommended) const TabLoading.nextPage(),
      ReplyActionButton(
        disabled: cubit.isRepliedFromRecommendations,
        loading: cubit.isSendingReply,
        onPressed: () => cubit.sendReply(table),
      ),
    ];
  }
}
