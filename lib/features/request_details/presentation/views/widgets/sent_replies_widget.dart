import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../data/config/reply_table_columns.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';
import 'replies_widget.dart';
import 'reply_units_filters.dart' show ReplyUnitsNotice;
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

        // من غير فلاتر ولا "تحميل المزيد": كل الردود المعلقة في جدول واحد
        // بنفس شكل جدول التوصيات
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReplyUnitsTable(
              rows: cubit.pendingRows,
              columns: cubit.pendingColumns,
              cellVisible: cubit.canSeePendingCell,
              showDetailsColumn: false,
              translateAccessories: true,
              headerLabels: ReplyTableColumns.recommendationHeaderLabels,
              coloredValues: true,
              // الملاحظات بتتفتح كاملة في ديالوج
              expandableTextKeys: const {'notes'},
              leading: [
                ReplyExtraColumn(
                  title: LangKeys.clientName.tr(),
                  width: 140,
                  cell: (_, row) => ReplyChipCell(
                    _orDash(cubit.pendingSenderFor(row.unit).name),
                    colorIndex: 0,
                  ),
                ),
                ReplyExtraColumn(
                  title: LangKeys.telephoneNumber.tr(),
                  width: 140,
                  // رقم العميل الراجع من الـ API (ownerPhone)، ولو مش متاح
                  // بيتعرض رقم الوسيط
                  cell: (_, row) => ReplyChipCell(
                    _orDash(_phoneFor(row.unit)),
                    colorIndex: 1,
                  ),
                ),
              ],
            ),
            // باقي الصفحات بتتجاب لوحدها، فبنعرض Loading لحد ما تخلص
            if (cubit.isLoadingMoreSentResponses)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Center(child: CustomLoading()),
              ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  /// أول رقم متاح: رقم العميل، وبعده رقم الوسيط (broker.phone ثم
  /// broker_user_phone)
  static String? _phoneFor(Map<String, dynamic> unit) {
    final broker = unit['broker'];
    final candidates = [
      unit['ownerPhone'],
      if (broker is Map) broker['phone'],
      unit['broker_user_phone'],
    ];
    for (final c in candidates) {
      final text = c?.toString().trim() ?? '';
      if (text.isNotEmpty && text != 'null') return text;
    }
    return null;
  }

  static String _orDash(String? v) =>
      (v == null || v.trim().isEmpty) ? '-' : v;
}
