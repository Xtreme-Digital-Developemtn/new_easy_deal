import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../data/config/reply_table_columns.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';
import 'replies_widget.dart';
import 'reply_units_filters.dart' show ReplyUnitsNotice;
import 'reply_units_table.dart';

/// تاب "توصيات الوحدات" (request-recommendations في الويب).
/// API: `GET requests/recommend/units/{requestId}/{brokerId}` + source و
/// compoundScope. الوسيط بيختار وحدات ويرد بيها على الطلب.
class RecommendedWidget extends StatefulWidget {
  const RecommendedWidget({super.key});

  @override
  State<RecommendedWidget> createState() => _RecommendedWidgetState();
}

class _RecommendedWidgetState extends State<RecommendedWidget> {
  RequestDetailsCubit get _cubit => context.read<RequestDetailsCubit>();
  int? get _requestId => _cubit.requestDetailsModel?.data?.id;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_cubit.recommendedList.isEmpty) _fetch();
    });
  }

  void _fetch() {
    if (_requestId != null) _cubit.getRecommendedUnits(requestId: _requestId!);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestDetailsCubit, RequestDetailsStates>(
      builder: (context, state) {
        final cubit = _cubit;
        final rows = cubit.recommendedRows;
        final loading = state is GetRecommendedLoadingState && rows.isEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // الطلب منتهي: رسالة "تم إكمال الطلب" ومن غير فلاتر، والجدول
            // يفضل ظاهر لو فيه وحدات
            if (cubit.isFinished)
              ReplyUnitsNotice(
                success: true,
                title: LangKeys.requestCompletedTitle.tr(),
                message: LangKeys.requestCompletedMessage.tr(),
              ),
            if (loading)
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Center(child: CustomLoading()),
              )
            else if (state is GetRecommendedErrorState && rows.isEmpty)
              ReplyErrorRetry(message: state.error, onRetry: _fetch)
            else if (rows.isEmpty && !cubit.isFinished)
              ReplyUnitsNotice(
                title: LangKeys.noMatchingUnits.tr(),
                message: LangKeys.noRecommendationsMessage.tr(),
              )
            else if (rows.isNotEmpty) ...[
              // من غير سطر الإجمالي: كل التوصيات بتتجاب وتتعرض مرة واحدة
              ReplyUnitsTable(
                rows: rows,
                columns: cubit.recommendedColumns,
                zeroDefaultPriceKeys: ReplyTableColumns.zeroDefaultPriceKeys,
                showDetailsColumn: false,
                translateAccessories: true,
                headerLabels: ReplyTableColumns.recommendationHeaderLabels,
                coloredValues: true,
                selectedIds: cubit.selectedRecommendedUnitIds,
                allSelected:
                    cubit.isAllSelected(ReplyTableKind.recommendations),
                onToggle: (id, v) => cubit.toggleUnitSelection(
                    ReplyTableKind.recommendations, id, v),
                onToggleAll: (v) =>
                    cubit.toggleAllUnits(ReplyTableKind.recommendations, v),
              ),
              // باقي الصفحات بتتجاب لوحدها، فبنعرض Loading لحد ما تخلص
              if (cubit.isLoadingMoreRecommended)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Center(child: CustomLoading()),
                ),
              ReplyActionButton(
                disabled: cubit.isRepliedFromRecommendations,
                loading: cubit.isSendingReply,
                onPressed: () =>
                    cubit.sendReply(ReplyTableKind.recommendations),
              ),
            ],
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}
