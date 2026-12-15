import '../../../../../main_imports.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';
import 'recommended_widget.dart';
import 'replies_widget.dart';
import 'request_history_widget.dart';
import 'request_overview.dart';
import 'sent_replies_widget.dart';

class RequestDetailsTabContent extends StatelessWidget {
  const RequestDetailsTabContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestDetailsCubit, RequestDetailsStates>(
      builder: (context, _) {
        final cubit = RequestDetailsCubit.get(context);
        return switch (cubit.displayedTab) {
          RequestDetailsTab.overview => RequestOverview(
            data: cubit.requestDetailsModel?.data,
          ),
          // requests/recommend/units/{requestId}/{brokerId}
          RequestDetailsTab.recommendations => const RecommendedWidget(),
          // requests/history/{requestId}
          RequestDetailsTab.history => const RequestHistoryWidget(),
          // تاب "الردود المستلمة" — request/replies
          RequestDetailsTab.replies => const RepliesWidget(),
          // تاب "الردود المرسلة (المعلقة)" — unit/list-sent-unit-requests
          RequestDetailsTab.pendingReplies => const SentRepliesWidget(),
        };
      },
    );
  }
}
