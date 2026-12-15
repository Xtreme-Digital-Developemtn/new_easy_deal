import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../config/request_details_style.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';

class RequestDetailsTabs extends StatelessWidget {
  const RequestDetailsTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestDetailsCubit, RequestDetailsStates>(
      buildWhen: (_, current) =>
          current is RequestDetailsChangeTabState ||
          current is GetRequestDetailsSuccessState,
      builder: (context, _) {
        final cubit = RequestDetailsCubit.get(context);

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              // التابات الظاهرة بتتحدد في الكيوبت حسب الدور ونوع الطلب
              for (final (i, tab) in cubit.visibleTabs.indexed) ...[
                if (i > 0) const SizedBox(width: 12),
                _TabButton(
                  tab: tab,
                  isSelected: cubit.selectedTab == tab,
                  onTap: () => cubit.changeTab(tab),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  final RequestDetailsTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  String get _titleKey => switch (tab) {
    RequestDetailsTab.overview => LangKeys.tabOverview,
    RequestDetailsTab.recommendations => LangKeys.tabUnitRecommendations,
    RequestDetailsTab.history => LangKeys.tabHistory,
    RequestDetailsTab.replies => LangKeys.tabReceivedReplies,
    RequestDetailsTab.pendingReplies => LangKeys.tabSentReplies,
  };

  @override
  Widget build(BuildContext context) {
    const navy = RequestDetailsColors.navy;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? navy : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? navy : const Color(0xffD5DEFF),
          ),
        ),
        child: Text(
          _titleKey.tr(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : navy,
          ),
        ),
      ),
    );
  }
}
