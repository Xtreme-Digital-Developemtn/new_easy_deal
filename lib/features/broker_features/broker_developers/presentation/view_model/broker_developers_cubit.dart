import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../../../../main_imports.dart';
import '../../../../broker_features/boker_data/data/models/broker_units_model.dart';
import '../../../../request_details/presentation/view_model/paged_list.dart';
import '../../../../unit_details/data/models/unit_details_response.dart';
import '../../data/models/models_response.dart';
import '../../data/models/developer_projects_model.dart';
import '../../data/models/developer_sales_model.dart' hide Project;
import '../../data/models/developers_model.dart';
import '../../data/repos/broker_developers_repo.dart';
import 'broker_developers_states.dart';

class BrokerDevelopersCubit extends Cubit<BrokerDevelopersStates> {
  BrokerDevelopersCubit(this.brokerDevelopersRepo)
    : super(BrokerDevelopersInitState());

  BrokerDevelopersRepo? brokerDevelopersRepo;

  static BrokerDevelopersCubit get(context) => BlocProvider.of(context);

  DevelopersModel? developersModel;
  DeveloperProjectsModel? developerProjectsModel;
  Map<String, dynamic>? _currentFilters;

  Map<String, dynamic>? get currentFilters => _currentFilters;

  final ImagePicker picker = ImagePicker();

  File? contractImage;
  File? contractIdFront;
  File? contractIdBack;
  File? contractCommercialRegistry;
  File? contractTaxCard;

  Future<void> pickContractImage() async {
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (pickedFile != null) {
      contractImage = File(pickedFile.path);
      emit(BrokerDevelopersInitState());
    }
  }

  Future<void> pickContractIdFront() async {
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (pickedFile != null) {
      contractIdFront = File(pickedFile.path);
      emit(BrokerDevelopersInitState());
    }
  }

  Future<void> pickContractIdBack() async {
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (pickedFile != null) {
      contractIdBack = File(pickedFile.path);
      emit(BrokerDevelopersInitState());
    }
  }

  Future<void> pickContractCommercialRegistry() async {
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (pickedFile != null) {
      contractCommercialRegistry = File(pickedFile.path);
      emit(BrokerDevelopersInitState());
    }
  }

  Future<void> pickContractTaxCard() async {
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (pickedFile != null) {
      contractTaxCard = File(pickedFile.path);
      emit(BrokerDevelopersInitState());
    }
  }

  void clearContractFiles() {
    contractImage = null;
    contractIdFront = null;
    contractIdBack = null;
    contractCommercialRegistry = null;
    contractTaxCard = null;
  }

  Future<void> sendContractRequest({
    required int brokerId,
    required int developerId,
  }) async {
    emit(ContractRequestLoadingState());
    var result = await brokerDevelopersRepo!.sendContractRequest(
      brokerId: brokerId,
      developerId: developerId,
      image: contractImage,
      idFront: contractIdFront,
      idBack: contractIdBack,
      commercialRegistryImage: contractCommercialRegistry,
      taxCardImage: contractTaxCard,
    );
    return result.fold(
      (failure) {
        emit(ContractRequestErrorState(failure.errMessage));
      },
      (data) async {
        clearContractFiles();
        emit(
          ContractRequestSuccessState(
            data['message']?.toString() ?? 'تم إرسال الطلب بنجاح',
          ),
        );
      },
    );
  }

  Future<void> getDevelopers({Map<String, dynamic>? filters}) async {
    _currentFilters = filters;
    emit(GetDevelopersLoadingState());
    var result = await brokerDevelopersRepo!.getDevelopers(filters: filters);
    return result.fold(
      (failure) {
        emit(GetDevelopersErrorState(failure.errMessage));
      },
      (data) async {
        developersModel = data;
        emit(GetDevelopersSuccessState(data));
      },
    );
  }

  Future<void> getDeveloperProjects(
    int developerId, {
    Map<String, dynamic>? filters,
  }) async {
    emit(GetDeveloperProjectsLoadingState());
    var result = await brokerDevelopersRepo!.getDeveloperProjects(
      developerId,
      filters: filters,
    );
    return result.fold(
      (failure) {
        emit(GetDeveloperProjectsErrorState(failure.errMessage));
      },
      (data) async {
        developerProjectsModel = data;
        emit(GetDeveloperProjectsSuccessState(data));
      },
    );
  }

  ModelsResponse? projectModelsResponse;
  DeveloperSalesModel? developerSalesModel;

  Future<void> getDeveloperSales(int developerId, {int? projectId}) async {
    emit(GetDeveloperSalesLoadingState());
    var result = await brokerDevelopersRepo!.getDeveloperSales(
      developerId,
      projectId: projectId,
    );
    return result.fold(
      (failure) {
        emit(GetDeveloperSalesErrorState(failure.errMessage));
      },
      (data) async {
        developerSalesModel = data;
        emit(GetDeveloperSalesSuccessState(data));
      },
    );
  }

  final _projectModels = PagedList<ModelData>(
    idOf: (model) => int.tryParse(model.id?.toString() ?? ''),
    pageSize: 100,
  );

  /// بيجيب كل نماذج المشروع صفحة ورا صفحة، عشان البحث والعدد في الشاشة
  /// يبقوا على كل النماذج.
  Future<void> getProjectModels(int projectId) {
    return _projectModels.loadAll<ModelsResponse>(
      fetch: (limit, offset) => brokerDevelopersRepo!.getProjectModels(
        projectId,
        limit: limit,
        offset: offset,
      ),
      itemsOf: (page) => page.data,
      totalOf: (page) => page.count,
      isCancelled: () => isClosed,
      onStart: () => emit(GetProjectModelsLoadingState()),
      onPage: (page, _) {
        final response = ModelsResponse(
          status: page.status,
          message: page.message,
          data: _projectModels.items,
          count: _projectModels.totalCount,
        );
        projectModelsResponse = response;
        emit(GetProjectModelsSuccessState(response));
      },
      onError: (error, isFirstPage) => emit(
        isFirstPage
            ? GetProjectModelsErrorState(error)
            : LoadMoreProjectModelsErrorState(error),
      ),
    );
  }

  BrokerUnitsModel? modelUnitsResponse;

  Future<void> getModelUnits(int modelId) async {
    emit(GetModelUnitsLoadingState());
    var result = await brokerDevelopersRepo!.getModelUnits(modelId);
    return result.fold(
      (failure) {
        emit(GetModelUnitsErrorState(failure.errMessage));
      },
      (data) async {
        modelUnitsResponse = data;
        emit(GetModelUnitsSuccessState(data));
      },
    );
  }

  UnitDetailsResponse? unitDetailsResponse;

  Future<void> getUnitDetails(int unitId) async {
    emit(GetUnitDetailsLoadingState());
    var result = await brokerDevelopersRepo!.getUnitDetails(unitId);
    return result.fold(
      (failure) {
        emit(GetUnitDetailsErrorState(failure.errMessage));
      },
      (data) async {
        unitDetailsResponse = data;
        emit(GetUnitDetailsSuccessState(data));
      },
    );
  }

  Future<void> updateProject({
    required int projectId,
    required ProjectData project,
  }) async {
    emit(EditProjectLoading());
    final result = await brokerDevelopersRepo!.updateProject(
      projectId: projectId,
      project: project,
    );
    result.fold(
      (failure) => emit(EditProjectError(failure.errMessage)),
      (updatedProject) => emit(EditProjectSuccess(updatedProject)),
    );
  }
}
