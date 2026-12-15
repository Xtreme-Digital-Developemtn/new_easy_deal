import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/utils/toast/toast.dart';
import '../../../../main_imports.dart';
import '../../../profile/presentation/view_model/profile_cubit.dart';
import '../../../profile/presentation/view_model/profile_states.dart';
import '../view_model/requests_cubit.dart';
import '../view_model/requests_states.dart';
import 'widgets/requests_count.dart';
import 'widgets/requests_error_view.dart';
import 'widgets/requests_filter.dart';
import 'widgets/requests_list.dart';
import 'widgets/requests_tabs.dart';

class RequestsView extends StatefulWidget {
  const RequestsView({super.key});

  @override
  State<RequestsView> createState() => _RequestsViewState();
}

class _RequestsViewState extends State<RequestsView> {
  /// المسافة من آخر القايمة اللي بنبدأ عندها تحميل الصفحة اللي بعدها
  static const double _loadMoreThreshold = 200;

  final ScrollController _scrollController = ScrollController();
  RequestsFilterResult? _appliedFilters;
  bool _didFetch = false;

  RequestsCubit get _cubit => context.read<RequestsCubit>();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // الشاشة بتتبني جوه IndexedStack أول ما الـ Layout يفتح، يعني قبل ما
    // البروفايل يخلّص تحميل. فبنأجّل أول نداء لحد ما يبقى معانا userId،
    // وإلا كان بيطلع خطأ في أول مرة بس.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _fetchWhenProfileReady(),
    );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetch() => _cubit.fetchAllTypes(
    context: context,
    filters: _appliedFilters?.toQueryParams(),
  );

  void _fetchWhenProfileReady() {
    if (_didFetch || !mounted) return;
    if (context.read<ProfileCubit>().clientProfileModel?.data?.id == null) {
      return;
    }
    _didFetch = true;
    _fetch();
  }

  /// إعادة تحميل بنفس الفلاتر المطبّقة — بتستخدم في السحب للتحديث، وبعد
  /// الرجوع من تفاصيل الطلب عشان الحالة تتحدّث على الكارت، وبعد إنشاء طلب
  /// عشان الطلب الجديد يظهر.
  Future<void> _refresh() async {
    if (!mounted) return;
    if (!_didFetch) {
      _fetchWhenProfileReady();
      return;
    }
    await _fetch();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.maxScrollExtent <= 0 ||
        position.pixels < position.maxScrollExtent - _loadMoreThreshold) {
      return;
    }
    if (_cubit.currentHasMore && !_cubit.isLoadingMore) {
      _cubit.loadMore(context: context);
    }
  }

  void _onFilterApplied(RequestsFilterResult? filters) {
    setState(() => _appliedFilters = filters);
    _fetch();
  }

  Future<void> _openCreateRequest() async {
    await context.pushNamed(Routes.createRequestView);
    _refresh();
  }

  void _onProfileStateChanged(BuildContext context, ProfileStates state) {
    if (state is GetClientProfileSuccessState) {
      _fetchWhenProfileReady();
    } else if (state is GetClientProfileErrorState && !_didFetch) {
      // البروفايل نفسه فشل، فبنخلي شاشة الطلبات توري رسالة الخطأ
      // وزرار إعادة التحميل بدل ما تفضل معلّقة على السكيليتون.
      _didFetch = true;
      _cubit.fetchAllTypes(context: context);
    }
  }

  /// أكشنز الـ popup بتاعة الكارت: نفس توستات تفاصيل الطلب.
  /// إعادة تحميل الليستة بتتم من الكارت بعد ما القائمة تقفل (مش هنا) عشان
  /// السياق بتاع القائمة المفتوحة مايتدمرش.
  void _onRequestsStateChanged(BuildContext context, RequestsStates state) {
    if (state is UpdateRequestStatusSuccessState) {
      Toast.showSuccessToast(msg: state.message, context: context);
    } else if (state is MakeUnitSuccessState) {
      Toast.showSuccessToast(msg: state.message, context: context);
    } else if (state is UpdateRequestStatusErrorState) {
      Toast.showErrorToast(msg: state.error, context: context);
    } else if (state is MakeUnitErrorState) {
      Toast.showErrorToast(msg: state.error, context: context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocListener<ProfileCubit, ProfileStates>(
          listener: _onProfileStateChanged,
          child: Padding(
            padding: EdgeInsets.all(12.r),
            child: BlocConsumer<RequestsCubit, RequestsStates>(
              listener: _onRequestsStateChanged,
              builder: _buildBody,
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateRequest,
        backgroundColor: AppColors.primaryDark,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildBody(BuildContext context, RequestsStates state) {
    final cubit = _cubit;

    if (state is GetAllRequestsErrorState) {
      return RequestsErrorView(
        message: state.error,
        onReload: () => cubit.fetchAllTypes(context: context),
      );
    }

    // حالة البداية برضه تحميل، عشان مايظهرش «لا توجد طلبات»
    // في اللحظة اللي بين فتح التاب وأول نداء.
    final isLoading =
        state is GetAllRequestsLoadingState || state is RequestsInitState;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Skeletonizer(
          enabled: isLoading,
          child: RequestsCount(
            count: cubit.displayCount,
            currentFilters: _appliedFilters,
            onFilterApplied: _onFilterApplied,
          ),
        ),
        Gap(24.h),
        if (cubit.isBroker)
          Skeletonizer(
            enabled: isLoading,
            child: RequestsTabs(cubit: cubit),
          ),
        Gap(24.h),
        RequestsList(
          controller: _scrollController,
          data: cubit.currentList,
          receiverNames: cubit.currentReceiverNames,
          isLoading: isLoading,
          isLoadingMore: cubit.isLoadingMore,
          onRefresh: _refresh,
        ),
      ],
    );
  }
}
