import 'package:easy_localization/easy_localization.dart';
import 'package:easy_deal/core/shared_widgets/error_ui.dart';
import 'package:easy_deal/core/utils/contact_launcher.dart';
import 'package:easy_deal/core/utils/toast/toast.dart';
import 'package:easy_deal/features/request_details/presentation/view_model/request_details_cubit.dart';
import 'package:easy_deal/features/request_details/presentation/view_model/request_details_states.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_actions.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_details_tab_content.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_header.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_info_grid.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/reviews_tabs.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/rate_broker_dialog.dart';
import 'package:easy_deal/main_imports.dart';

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

  void _maybeScrollToTabs() {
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<RequestDetailsCubit>();
      final id = widget.requestId ?? 0;
      // تحميل أوتوماتيك أول ما الصفحة تفتح. نجاح تحميل الطلب بيجيب بيانات
      // التابات الظاهرة بس (loadVisibleTabsData) حسب الدور ونوع الطلب.
      if (cubit.requestDetailsModel == null) {
        cubit.requestDetails(requestId: id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // زرار الرجوع (الهاردوير/السوايب) لازم يرجّع نفس نتيجة زرار الـAppBar
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        context.pop(_hasChanges);
      },
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      appBar: GlobalAppBar(
        title: LangKeys.requestDetails,
        backgroundColor: AppColors.primaryDark,
        textColor: AppColors.white,
        iconColor: AppColors.white,
        onBack: () => context.pop(_hasChanges),
      ),
      body: BlocConsumer<RequestDetailsCubit, RequestDetailsStates>(
        listener: (context, state) {
          if (state is GetRequestDetailsSuccessState) {
            _maybeScrollToTabs();
          } else if (state is UpdateRequestStatusSuccessState) {
            _hasChanges = true;
            Toast.showSuccessToast(
              msg: state.model.message ?? LangKeys.statusUpdatedSuccessfully.tr(),
              context: context,
            );
          } else if (state is UpdateRequestStatusErrorState) {
            Toast.showErrorToast(msg: state.error, context: context);
          } else if (state is MakeUnitSuccessState) {
            _hasChanges = true;
            Toast.showSuccessToast(
              msg: state.model.message ?? LangKeys.savedToDirectUnits.tr(),
              context: context,
            );
          } else if (state is MakeUnitErrorState) {
            Toast.showErrorToast(msg: state.error, context: context);
          } else if (state is RequestDetailsWarningState) {
            Toast.showErrorToast(msg: state.message, context: context);
          } else if (state is RequestDetailsActionSuccessState) {
            _hasChanges = true;
            Toast.showSuccessToast(msg: state.message, context: context);
          } else if (state is RequestDetailsActionErrorState) {
            Toast.showErrorToast(msg: state.message, context: context);
          } else if (state is ShowRateBrokerState) {
            RateBrokerDialog.show(context, brokerId: state.brokerId);
          } else if (state is OpenAssignForNewRequestState) {
            context.pushNamed(
              Routes.assignToBrokerView,
              arguments: {'requestId': state.requestId},
            );
          }
        },
        buildWhen: (prev, curr) =>
            curr is GetRequestDetailsLoadingState ||
            curr is GetRequestDetailsErrorState ||
            curr is GetRequestDetailsSuccessState ||
            curr is UpdateRequestStatusSuccessState ||
            curr is MakeUnitLoadingState ||
            curr is MakeUnitSuccessState ||
            curr is MakeUnitErrorState ||
            curr is RequestDetailsInitState,
        builder: (context, state) {
          var requestDetailsCubit = context.read<RequestDetailsCubit>();
          final hasModel = requestDetailsCubit.requestDetailsModel != null;
          if (state is GetRequestDetailsLoadingState ||
              (!hasModel && state is! GetRequestDetailsErrorState)) {
            return CustomLoading();
          }
          if (state is GetRequestDetailsErrorState) {
            return ErrorWidgetUi(
              // بدون ده الرسالة الحقيقية بتضيع وبيظهر نص عام مش بيساعد في التشخيص
              message: state.error,
              isFullScreen: true,
              onRetry: () {
                requestDetailsCubit.requestDetails(
                  requestId: widget.requestId ?? 10,
                );
              },
            );
          }
          final details = requestDetailsCubit.requestDetailsModel?.data;
          final userId =
              details?.user?.id ?? CacheHelper.getData(key: StorageKeys.userId);
          final unitId = details?.id ?? widget.requestId ?? 10;

          void updateStatus(String status) {
            requestDetailsCubit.updateRequestStatus(
              requestId: widget.requestId ?? 10,
              status: status,
              userId: userId.toString(),
              unitId: unitId.toString(),
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                RequestHeader(requestId: widget.requestId),
                Gap(16.h),

                /// كل المحتوى تحت الهيدر جوه مسافات جانبية موحدة
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // كل زرار بيجي null لو شرط ظهوره مش متحقق فما بيظهرش
                      // (نفس شروط render-request.component.html)
                      RequestActions(
                        // إرسال لوسطاء: ظاهر دايماً، والطلب المنتهي بيظهر
                        // تحذير ومفيش انتقال
                        onAssignBrokerTap: () {
                          if (!requestDetailsCubit.tryOpenAssignToBrokers()) {
                            return;
                          }
                          context.pushNamed(
                            Routes.assignToBrokerView,
                            arguments: {'requestId': widget.requestId},
                          );
                        },
                        // طلب منتهي: صاحب الطلب والحالة new أو in_processing
                        onCompleteTap: requestDetailsCubit.canFinishRequest
                            ? () => updateStatus('finished')
                            : null,
                        // بدء المعالجة: وسيط والحالة new
                        onStartProcessingTap:
                            requestDetailsCubit.canStartProcessing
                                ? () => updateStatus('in_processing')
                                : null,
                        // حفظ في العقارات المباشرة: وسيط + بيع/تأجير + صاحب
                        // الطلب client + العميل بعته له مباشرة
                        onSaveToDirectUnitsTap: requestDetailsCubit.canMakeUnit
                            ? () => requestDetailsCubit.makeUnit(
                                  requestId: widget.requestId,
                                )
                            : null,
                        isSavingToDirectUnits:
                            requestDetailsCubit.isMakingUnit,
                        // واتساب على رقم صاحب الطلب: وسيط ومش صاحب الطلب
                        onWhatsAppTap: requestDetailsCubit.canWhatsAppOwner &&
                                ContactLauncher.hasPhone(details?.user?.phone)
                            ? () => ContactLauncher.whatsApp(
                                  context,
                                  details?.user?.phone,
                                )
                            : null,
                      ),
                      Gap(16.h),
                      const RequestInfoGrid(),
                      Gap(16.h),
                      KeyedSubtree(
                        key: _tabsKey,
                        child: const RequestDetailsTabs(),
                      ),
                      Gap(16.h),
                      const RequestDetailsTabContent(),
                    ],
                  ),
                ),
                Gap(24.h),
              ],
            ),
          );
        },
      ),
    );
  }
}
