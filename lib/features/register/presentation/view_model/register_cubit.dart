import 'dart:io';

import 'package:easy_deal/features/register/data/models/register_model.dart';
import 'package:easy_deal/features/register/presentation/view_model/register_states.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_consts/session_cache.dart';
import '../../../../main_imports.dart';
import '../../data/models/send_otp_model.dart';
import '../../data/models/verify_otp_model.dart';
import '../../data/repos/register_repo.dart';

class RegisterCubit extends Cubit<RegisterStates> {
  RegisterCubit(this.registerRepo) : super(RegisterInitState());

  RegisterRepo? registerRepo;

  static RegisterCubit get(context) => BlocProvider.of(context);

  int activeStep = 0;

  changeStepperIndex(int index) {
    activeStep = index;
    emit(ChangeStepperIndexState(activeStep));
  }

  bool otpVerified = false;

  List<String> stepsNames = [
    LangKeys.type.tr(),
    LangKeys.gender.tr(),
    LangKeys.complete.tr(),
    LangKeys.verifyCode.tr(),
    LangKeys.password.tr(),
  ];


  int selectTypeIndex = 0;
  String? role;

  void selectType(typeIndex) {
    selectTypeIndex = typeIndex;
    role = selectTypeIndex == 1 ? "client": "broker";
    CacheHelper.saveData(
      key: "userRole",
      value: selectTypeIndex == 1 ? "client" : "broker",
    );
    emit(SelectTypeState());
  }

  int selectGenderIndex = 0;

  String? gender;
  void selectGender(genderIndex) {
    selectGenderIndex = genderIndex;
    gender = selectGenderIndex == 1 ? "male": "female";
    emit(SelectGenderState());
  }

  int selectBrokerIndex = 0;

  void selectBroker(genderIndex) {
    selectBrokerIndex = genderIndex;
    emit(SelectBrokerState());
  }

  int selectServiceIndex = 0;

  void selectService(serviceIndex) {
    selectServiceIndex = serviceIndex;
    emit(SelectServiceState());
  }

  String phoneNumber = '';
  var nameCon = TextEditingController();
  var phoneCon = TextEditingController();
  var emailCon = TextEditingController();
  final formKey = GlobalKey<FormState>();
  var passwordCon = TextEditingController();
  var confirmPasswordCon = TextEditingController();
  bool isPasswordVisible = true;
  bool isConfirmPasswordVisible = true;

  changePasswordVisible() {
    isPasswordVisible = !isPasswordVisible;
    emit(ChangePasswordVisibleState());
  }

  changeConfirmPasswordVisible() {
    isConfirmPasswordVisible = !isConfirmPasswordVisible;
    emit(ChangeConfirmPasswordVisibleState());
  }

  final ValueNotifier<bool> isFormValid = ValueNotifier(false);
  //
  // void validateForm() {
  //   final valid = formKey.currentState?.validate() ?? false;
  //   isFormValid.value = valid;
  // }
  bool hasUserInteracted = false;
  void validateForm() {
    if (!hasUserInteracted) return;

    final isValid = formKey.currentState?.validate() ?? false;
    isFormValid.value = isValid;
  }

  void onUserInteraction() {
    hasUserInteracted = true;
    validateForm();
  }

  bool hasPasswordInteracted = false;
  void onPasswordInteraction(GlobalKey<FormState> formKey) {
    hasPasswordInteracted = true;
    final isValid = formKey.currentState?.validate() ?? false;
    isFormValid.value = isValid;
  }



  RegisterModel? registerModel;
  Future<void> register({
    required String fullName,
    required String phone,
    required String password,
    required String passwordConfirmation,
    required String gender,
    required String email,
    required File? image,
    List<int>? areaIds,
    List<int>? subAreas,
    Map<String, List<String>>? specializationScopes,
    int brokerTypeIndex = 0,
  })
  async {
    emit(SignUpLoading());
    final formData = FormData();
    formData.fields.addAll([
      MapEntry("fullName", fullName),
      MapEntry("phone", "0$phone"),
      MapEntry("role", CacheHelper.getData(key: "userRole")),
      MapEntry("password", password),
      MapEntry("password_confirmation", passwordConfirmation),
      MapEntry("gender", gender),
    ]);
    // الإيميل اختياري: لو فاضي مابنبعتوش خالص بدل ما نبعت قيمة فاضية
    // والسيرفر يرفضها كإيميل غير صالح.
    if (email.trim().isNotEmpty) {
      formData.fields.add(MapEntry("email", email.trim()));
    }
    if (image != null) {
      formData.files.add(MapEntry("image",
          await MultipartFile.fromFile(image.path, filename: image.path.split('/').last)));
    }
    if (CacheHelper.getData(key: "userRole") == "broker") {
      final type = brokerTypeIndex == 1 ? "independent" : "real_estate_brokage_company";
      formData.fields.add(MapEntry("type", type));
    }
    if (areaIds != null) {
      for (final areaId in areaIds) {
        formData.fields.add(MapEntry("areaIds[]", areaId.toString()));
      }
    }
    if (subAreas != null) {
      for (final subAreaId in subAreas) {
        formData.fields.add(MapEntry("subAreas[]", subAreaId.toString()));
      }
    }
    if (specializationScopes != null) {
      specializationScopes.forEach((category, values) {
        for (final value in values) {
          formData.fields.add(MapEntry("specializationScopes[$category][]", value));
        }
      });
    }
    final result = await registerRepo!.register(data: formData);
    return result.fold((failure) {
      emit(SignUpError(failure.errMessage));
    }, (data) async {
      registerModel = data;
      // الحفظ كله لازم يخلص *قبل* الـ emit: اللي بيسمع النجاح بينقل فوراً
      // لشاشات بتقرأ التوكن والـ userId المخزّنين.
      // نفس منطق تسجيل الدخول: ننضّف هوية أي أكونت سابق، وبعدين نخزّن
      // بيانات الأكونت الجديد كاملة (brokerId كان ناقص فشاشات الوسيط
      // كانت بتفضل فاضية بعد التسجيل لحد ما يسجّل دخول من تاني).
      await SessionCache.clear();
      await CacheHelper.saveData(key: "userRole", value: data.data!.role);
      await CacheHelper.saveData(key: "userEmail", value: data.data!.email);
      await CacheHelper.saveData(key: "userId", value: data.data!.id);
      await CacheHelper.saveData(key: "userPhone", value: data.data!.phone);
      await CacheHelper.saveData(key: "brokerId", value: data.data!.brokerId);
      await CacheTokenManger.saveUserToken(data.data!.authToken!);
      // await cacheUserInfo(
      //   token: "${data.data!.authToken}",
      //   phone: data.data!.phone.toString(),
      //   id:  data.data!.id!,
      //   email: "${data.data!.email}",
      //   role: "${data.data!.role}",
      // );
      emit(SignUpSuccess(data));
      clearControllers();
    });
  }

  clearControllers(){
    nameCon.clear();
    emailCon.clear();
    passwordCon.clear();
    confirmPasswordCon.clear();
    phoneNumber='';
    phoneCon.clear();
    emit(RegisterInitState());
  }

  cacheUserInfo({required String token ,
    required String phone ,
    required int id ,
    required String email,
    required String role,
  })
  async {
    await CacheTokenManger.saveUserToken(token);
    CacheHelper.saveData(key: "userPhone", value: phone);
    CacheHelper.saveData(key: "userId", value: id);
    CacheHelper.saveData(key: "userEmail", value: email);
    CacheHelper.saveData(key: "userRole", value: role);
  }



  // ==================== Send Otp ====================
  SendOtpModel? sendOtpModel;
  Future<void> sendOtp({
    required String phone,
  })
  async {
    emit(SendOtpLoadingState());
    final result = await registerRepo!.sendOtp(phone:phone);
    return result.fold(
          (failure) {
        emit(SendOtpErrorState(failure.errMessage));
      },
          (data) async {
        sendOtpModel = data;
        emit(SendOtpSuccessState(data));
        CacheHelper.saveData(key: "phone", value: phone);
      },
    );
  }


  // ==================== Verify Otp ====================
  VerifyOtpModel? verifyOtpModel;
  Future<void> verifyOtp({
    required String otp,required String phone
  })
  async {
    emit(VerifyOtpLoadingState());
    final result = await registerRepo!.verifyOtp(phone:phone,otp: otp);
    return result.fold(
          (failure) {
        emit(VerifyOtpErrorState(failure.errMessage));
      },
          (data) async {
        verifyOtpModel = data;
        emit(VerifyOtpSuccessState(data));
      },
    );
  }
}
