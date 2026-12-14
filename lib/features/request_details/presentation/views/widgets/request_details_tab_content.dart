import 'package:easy_deal/features/request_details/presentation/views/widgets/recommended_widget.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/replies_widget.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_history_widget.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_overview.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/sent_replies_widget.dart';

import '../../../../../main_imports.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';

class RequestDetailsTabContent extends StatelessWidget {
  const RequestDetailsTabContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestDetailsCubit, RequestDetailsStates>(
      builder: (context, state) {
        final cubit = RequestDetailsCubit.get(context);
        final data = cubit.requestDetailsModel?.data;

        // تاب مش ظاهر للمستخدم ده بيرجع لنظرة عامة
        final tab = cubit.visibleTabs.contains(cubit.selectedTab)
            ? cubit.selectedTab
            : RequestDetailsTab.overview;

        switch (tab) {
          case RequestDetailsTab.overview:
            return RequestOverview(data: data);

          case RequestDetailsTab.recommendations:
            // requests/recommend/units/{requestId}/{brokerId}
            return const RecommendedWidget();

          case RequestDetailsTab.history:
            // requests/history/{requestId}
            return const RequestHistoryWidget();

          case RequestDetailsTab.replies:
            // تاب "الردود المستلمة" — request/replies
            return const RepliesWidget();

          case RequestDetailsTab.pendingReplies:
            // تاب "الردود المرسلة (المعلقة)" — unit/list-sent-unit-requests
            return const SentRepliesWidget();
        }
      },
    );
  }
}
