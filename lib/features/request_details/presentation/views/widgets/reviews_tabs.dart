import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';

class RequestDetailsTabs extends StatelessWidget {
  const RequestDetailsTabs({super.key});

  static String _title(RequestDetailsTab tab) {
    switch (tab) {
      case RequestDetailsTab.overview:
        return LangKeys.tabOverview.tr();
      case RequestDetailsTab.recommendations:
        return LangKeys.tabUnitRecommendations.tr();
      case RequestDetailsTab.history:
        return LangKeys.tabHistory.tr();
      case RequestDetailsTab.replies:
        return LangKeys.tabReceivedReplies.tr();
      case RequestDetailsTab.pendingReplies:
        return LangKeys.tabSentReplies.tr();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestDetailsCubit, RequestDetailsStates>(
      buildWhen: (previous, current) =>
          current is RequestDetailsChangeTabState ||
          current is GetRequestDetailsSuccessState,
      builder: (context, state) {
        final cubit = RequestDetailsCubit.get(context);
        // التابات الظاهرة بتتحدد في الكيوبت حسب الدور ونوع الطلب
        final tabs = cubit.visibleTabs;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                _buildTab(
                  context: context,
                  title: _title(tabs[i]),
                  tab: tabs[i],
                  isSelected: cubit.selectedTab == tabs[i],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildTab({
    required BuildContext context,
    required String title,
    required RequestDetailsTab tab,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        RequestDetailsCubit.get(context).changeTab(tab);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(
          horizontal: 28,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xff202477)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? const Color(0xff202477)
                : const Color(0xffD5DEFF),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? Colors.white
                : const Color(0xff202477),
          ),
        ),
      ),
    );
  }
}
