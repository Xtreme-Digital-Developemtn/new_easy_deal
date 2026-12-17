import 'package:easy_deal/core/extensions/log_util.dart';
import '../../../../../main_imports.dart';
import '../../../../request_details/presentation/view_model/paged_list.dart';
import '../../data/models/broker_units_model.dart';
import '../../data/models/requests_check_advertisement_count_model.dart';
import '../../data/models/unit_make_request_model.dart';
import '../../data/models/unit_publish_as_ad_model.dart';
import '../../../../../core/errors/error_messages.dart';
import '../../data/repos/broker_data_repo.dart';
import 'broker_data_states.dart';

class BrokerDataCubit extends Cubit<BrokerDataStates> {
  BrokerDataCubit(this.brokerDataRepo) : super(BrokerDataInitState());

  BrokerDataRepo? brokerDataRepo;

  static BrokerDataCubit get(context) => BlocProvider.of(context);
  int? selectedUnitId;
  BrokerUnitsModel? brokerUnitsModel;

  final _units = PagedList<BrokerUnitData>(
    idOf: (unit) => unit.id,
    pageSize: 100,
  );

  /// فلاتر آخر تحميل، عشان [reloadBrokerUnits] يرجّع نفس القايمة المعروضة.
  Map<String, dynamic>? _unitsFilters;

  /// بيجيب كل وحدات الوسيط صفحة ورا صفحة، والجدول بيكبر مع كل صفحة توصل.
  Future<void> getBrokerUnits({required int brokerId, bool isRefresh = false, Map<String, dynamic>? filters}) async {
    _unitsFilters = filters;
    return _units.loadAll<BrokerUnitsModel>(
      fetch: (limit, offset) => brokerDataRepo!.getBrokerUnits(
        brokerId: brokerId,
        limit: limit,
        offset: offset,
        filters: filters,
      ),
      itemsOf: (page) => page.data,
      totalOf: (page) => page.count,
      isCancelled: () => isClosed,
      onStart: () {
        if (!isRefresh) emit(GetBrokerUnitsLoadingState());
      },
      onPage: (page, _) {
        final model = BrokerUnitsModel(
          status: page.status,
          message: page.message,
          data: _units.items,
          count: _units.totalCount,
        );
        brokerUnitsModel = model;
        emit(GetBrokerUnitsSuccessState(model));
      },
      onError: (error, isFirstPage) {
        final message = localizeErrorMessage(error);
        emit(
          isFirstPage
              ? GetBrokerUnitsErrorState(message)
              : LoadMoreBrokerUnitsErrorState(message),
        );
      },
    );
  }

  /// تحديث القايمة بعد إجراء على وحدة، بنفس الفلاتر الشغالة.
  Future<void> reloadBrokerUnits({required int brokerId, bool isRefresh = false}) {
    return getBrokerUnits(
      brokerId: brokerId,
      isRefresh: isRefresh,
      filters: _unitsFilters,
    );
  }

  RequestsCheckAdvertisementCountModel? requestsCheckAdvertisementCountModel;
  Future<void> requestsCheckAdvertisementCount() async {
    emit(GetRequestsCheckAdvertisementCountLoadingState());
    var result = await brokerDataRepo!.requestsCheckAdvertisementCount();
    return result.fold(
          (failure) {
        emit(GetRequestsCheckAdvertisementCountErrorState(localizeErrorMessage(failure.errMessage)));
      },
          (data) async {
            requestsCheckAdvertisementCountModel = data;
        emit(GetRequestsCheckAdvertisementCountSuccessState(data));
      },
    );
  }


  UnitPublishAsAdModel? unitPublishAsAdModel;
  Future<void> unitPublishAsAd({required int id, String? caption}) async {
    emit(UnitPublishAsAdLoadingState());
    var result = await brokerDataRepo!.unitPublishAsAd(id: id,caption: caption);
    return result.fold(
          (failure) {
        emit(UnitPublishAsAdErrorState(localizeErrorMessage(failure.errMessage)));
      },
          (data) async {
            unitPublishAsAdModel = data;
        emit(UnitPublishAsAdSuccessState(data));
      },
    );
  }


  Future<void> updateStatusUnitSold({required int id  }) async {
    emit(UpdateStatusUnitSoldLoadingState());
    var result = await brokerDataRepo!.updateStatusUnitSold(id: id );
    return result.fold(
          (failure) {
        emit(UpdateStatusUnitSoldErrorState(localizeErrorMessage(failure.errMessage)));
      },
          (data) async {
        emit(UpdateStatusUnitSoldSuccessState(data));
      },
    );
  }

  UnitMakeRequestModel? unitMakeRequestModel;
  Future<void> makeRequest({required int id , required int brokerId }) async {
    emit(MakeRequestLoadingState());
    var result = await brokerDataRepo!.makeRequest(id: id ,brokerId: brokerId);
    return result.fold(
          (failure) {
        emit(MakeRequestErrorState(localizeErrorMessage(failure.errMessage)));
      },
          (data) async {
            unitMakeRequestModel = data;
        emit(MakeRequestSuccessState(data));
      },
    );
  }

  Future<void> sendReply({required int brokerId, required int requestId, required int senderId, required List<int> unitIds}) async {
    emit(SendReplyLoadingState());
    var result = await brokerDataRepo!.sendReply(
        brokerId: brokerId,
        requestId: requestId,
        senderId: senderId,
        unitIds: unitIds
    );
    return result.fold(
      (failure) {
        emit(SendReplyErrorState(localizeErrorMessage(failure.errMessage)));
      },
      (data) async {
        emit(SendReplySuccessState(data));
      },
    );
  }

  /// بتبعت الرد لمجموعة طلبات واحد ورا التاني، وبتستنى كلهم يخلصوا
  /// قبل ما تبعت حالة واحدة فيها نتيجة كل طلب — عشان الشاشة متتقفلش
  /// عند أول نجاح وباقي الطلبات متتلغيش.
  Future<void> sendReplies({
    required int brokerId,
    required List<int> requestIds,
    required int senderId,
    required List<int> unitIds,
  }) async {
    if (requestIds.isEmpty) return;
    emit(SendRepliesLoadingState());

    final succeeded = <int>[];
    final failures = <int, String>{};
    String? successMessage;

    for (final requestId in requestIds) {
      final result = await brokerDataRepo!.sendReply(
        brokerId: brokerId,
        requestId: requestId,
        senderId: senderId,
        unitIds: unitIds,
      );
      result.fold(
        (failure) {
          failures[requestId] = localizeErrorMessage(failure.errMessage);
        },
        (data) {
          succeeded.add(requestId);
          if (data.message.isNotEmpty) {
            successMessage = data.message;
          }
        },
      );
    }

    emit(SendRepliesDoneState(
      succeededRequestIds: succeeded,
      failures: failures,
      successMessage: successMessage,
    ));
  }

  Future<void> updateUnit({required int id, required Map<String, dynamic> data}) async {
    logSuccess('📤 [UPDATE UNIT REQUEST] ID: $id');
    logSuccess('📤 [UPDATE UNIT REQUEST] Data: $data');
    emit(UpdateUnitLoadingState());
    var result = await brokerDataRepo!.updateUnit(id: id, data: data);
    return result.fold(
      (failure) {
        logSuccess('❌ [UPDATE UNIT CUBIT ERROR] ${localizeErrorMessage(failure.errMessage)}');
        emit(UpdateUnitErrorState(localizeErrorMessage(failure.errMessage)));
      },
      (data) async {
        logSuccess('✅ [UPDATE UNIT SUCCESS] $data');
        emit(UpdateUnitSuccessState(data));
      },
    );
  }
}