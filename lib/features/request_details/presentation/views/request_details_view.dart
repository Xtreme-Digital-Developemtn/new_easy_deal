import 'package:easy_localization/easy_localization.dart';

import '../../../../core/shared_widgets/error_ui.dart';
import '../../../../core/utils/contact_launcher.dart';
import '../../../../core/utils/toast/toast.dart';
import '../../../../main_imports.dart';
import '../view_model/request_details_cubit.dart';
import '../view_model/request_details_states.dart';
import 'widgets/rate_broker_dialog.dart';
import 'widgets/request_actions.dart';
import 'widgets/request_details_tab_content.dart';
import 'widgets/request_header.dart';
import 'widgets/request_info_grid.dart';
import 'widgets/reviews_tabs.dart';

class RequestDetailsView extends StatefulWidget {
  const RequestDetailsView({
    super.key,
    required this.requestId,
    this.scrollToTabs = false,
  });

  final int requestId;

  /// لو اتفتحت على تاب معيّن (الردود المستلمة/المرسلة) بننزل للتابات
  /// أول ما البيانات تحمل.
  final bool scrollToTabs;

  @override
  State<RequestDetailsView> createState() => _RequestDetailsViewState();
}

class _RequestDetailsViewState extends State<RequestDetailsView> {
  /// `true` لو اتعمل أكشن غيّر الطلب (تحديث حالة / حفظ في الوحدات المباشرة).
  /// بنرجّعها للشاشة اللي ورا عشان تعمل refresh، والرجوع العادي بيرجّع `false`
  /// فالليستة مبتعيدش تحميل نفسها من غير داعي.
  bool _hasChanges = false;

  final GlobalKey _tabsKey = GlobalKey();
  bool _didScrollToTabs = false;

  RequestDetailsCubit get _cubit => context.read<RequestDetailsCubit>();

  @override
  void initState() {
    super.initState();
    // تحميل أوتوماتيك أول ما الصفحة تفتح. نجاح تحميل الطلب بيجيب بيانات
    // التابات الظاهرة بس (loadVisibleTabsData) حسب الدور ونوع الطلب.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_cubit.requestDetailsModel == null) _fetch();
    });
  }

  void _fetch() => _cubit.requestDetails(requestId: widget.requestId);

  void _close() => context.pop(_hasChanges);

  void _scrollToTabsOnce() {
    if (!widget.scrollToTabs || _didScrollToTabs) return;
    _didScrollToTabs = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tabsContext = _tabsKey.currentContext;
      if (tabsContext == null) return;
      Scrollable.ensureVisible(
        tabsContext,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  void _openAssignToBrokers(int requestId) => context.pushNamed(
    Routes.assignToBrokerView,
    arguments: {'requestId': requestId},
  );

  // ================= تأثير حالات الكيوبت =================
  void _onStateChanged(BuildContext context, RequestDetailsStates state) {
    switch (state) {
      case GetRequestDetailsSuccessState():
        _scrollToTabsOnce();
      case UpdateRequestStatusSuccessState():
        _onRequestChanged(
          state.model.message ?? LangKeys.statusUpdatedSuccessfully.tr(),
        );
      case MakeUnitSuccessState():
        _onRequestChanged(
          state.model.message ?? LangKeys.savedToDirectUnits.tr(),
        );
      case RequestDetailsActionSuccessState():
        _onRequestChanged(state.message);
      case UpdateRequestStatusErrorState():
        _showError(state.error);
      case MakeUnitErrorState():
        _showError(state.error);
      case RequestDetailsWarningState():
        _showError(state.message);
      case RequestDetailsActionErrorState():
        _showError(state.message);
      case ShowRateBrokerState():
        RateBrokerDialog.show(context, brokerId: state.brokerId);
      case OpenAssignForNewRequestState():
        _openAssignToBrokers(state.requestId);
    }
  }

  void _onRequestChanged(String message) {
    _hasChanges = true;
    Toast.showSuccessToast(msg: message, context: context);
  }

  void _showError(String message) =>
      Toast.showErrorToast(msg: message, context: context);

  /// الشاشة كلها بتتبني تاني مع الحالات دي بس، والباقي كل ويدجت بتسمع لحالاتها
  static bool _shouldRebuild(_, RequestDetailsStates current) =>
      current is GetRequestDetailsLoadingState ||
      current is GetRequestDetailsErrorState ||
      current is GetRequestDetailsSuccessState ||
      current is UpdateRequestStatusSuccessState ||
      current is MakeUnitLoadingState ||
      current is MakeUnitSuccessState ||
      current is MakeUnitErrorState ||
      current is RequestDetailsInitState;

  // ================= البناء =================
  @override
  Widget build(BuildContext context) {
    return PopScope(
      // زرار الرجوع (الهاردوير/السوايب) لازم يرجّع نفس نتيجة زرار الـAppBar
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        appBar: GlobalAppBar(
          title: LangKeys.requestDetails,
          backgroundColor: AppColors.primaryDark,
          textColor: AppColors.white,
          iconColor: AppColors.white,
          onBack: _close,
        ),
        body: BlocConsumer<RequestDetailsCubit, RequestDetailsStates>(
          listener: _onStateChanged,
          buildWhen: _shouldRebuild,
          builder: _buildBody,
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, RequestDetailsStates state) {
    if (state is GetRequestDetailsErrorState) {
      return ErrorWidgetUi(
        // بدون ده الرسالة الحقيقية بتضيع وبيظهر نص عام مش بيساعد في التشخيص
        message: state.error,
        isFullScreen: true,
        onRetry: _fetch,
      );
    }
    if (state is GetRequestDetailsLoadingState ||
        _cubit.requestDetailsModel == null) {
      return const CustomLoading();
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          RequestHeader(requestId: widget.requestId),
          Gap(16.h),
          // كل المحتوى تحت الهيدر جوه مسافات جانبية موحدة
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildActions(context),
                Gap(16.h),
                const RequestInfoGrid(),
                Gap(16.h),
                KeyedSubtree(key: _tabsKey, child: const RequestDetailsTabs()),
                Gap(16.h),
                const RequestDetailsTabContent(),
              ],
            ),
          ),
          Gap(24.h),
        ],
      ),
    );
  }

  /// كل زرار بيجي null لو شرط ظهوره مش متحقق فما بيظهرش (نفس شروط
  /// render-request.component.html، وهي متشروحة في RequestPermissions)
  Widget _buildActions(BuildContext context) {
    final cubit = _cubit;
    final requestId = widget.requestId;
    final details = cubit.requestDetailsModel?.data;
    final ownerPhone = details?.user?.phone;

    void updateStatus(String status) {
      final userId =
          details?.user?.id ?? CacheHelper.getData(key: StorageKeys.userId);
      cubit.updateRequestStatus(
        requestId: requestId,
        status: status,
        userId: '$userId',
        unitId: '${details?.id ?? requestId}',
      );
    }

    return RequestActions(
      onAssignBrokerTap: () {
        if (cubit.tryOpenAssignToBrokers()) _openAssignToBrokers(requestId);
      },
      onCompleteTap: cubit.canFinishRequest
          ? () => updateStatus('finished')
          : null,
      onStartProcessingTap: cubit.canStartProcessing
          ? () => updateStatus('in_processing')
          : null,
      onSaveToDirectUnitsTap: cubit.canMakeUnit
          ? () => cubit.makeUnit(requestId: requestId)
          : null,
      isSavingToDirectUnits: cubit.isMakingUnit,
      onWhatsAppTap:
          cubit.canWhatsAppOwner && ContactLauncher.hasPhone(ownerPhone)
          ? () => ContactLauncher.whatsApp(context, ownerPhone)
          : null,
    );
  }
}
