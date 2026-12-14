import 'package:easy_deal/features/add_property/data/repos/add_property_repo_imple.dart';
import 'package:easy_deal/features/add_property/presentation/view_model/add_property_cubit.dart';
import 'package:easy_deal/features/add_property/presentation/views/add_property_view.dart';
import 'package:easy_deal/features/category_units/data/repos/category_units_repo_imple.dart';
 import 'package:easy_deal/features/edit_profile/data/repos/edit_profile_repo_imple.dart';
import 'package:easy_deal/features/edit_profile/presentation/view_model/edit_profile_cubit.dart';
import 'package:easy_deal/features/edit_profile/presentation/views/edit_advertisement_properties_view.dart';
import 'package:easy_deal/features/edit_profile/presentation/views/edit_email.dart';
import 'package:easy_deal/features/edit_profile/presentation/views/edit_mobile_number_view.dart';
import 'package:easy_deal/features/edit_profile/presentation/views/edit_name_view.dart';
import 'package:easy_deal/features/edit_profile/presentation/views/edit_profile_view.dart';
import 'package:easy_deal/features/edit_profile/presentation/views/edit_registration_papers_view.dart';
import 'package:easy_deal/features/home/data/repos/home_repo_imple.dart';
import 'package:easy_deal/features/home/presentation/views/home_view.dart';
import 'package:easy_deal/features/layout/presentation/view_model/layout_cubit.dart';
import 'package:easy_deal/features/layout/presentation/views/layout_view.dart';
import 'package:easy_deal/features/login/data/repos/login_repo_imple.dart';
import 'package:easy_deal/features/login/presentation/view_model/login_cubit.dart';
import 'package:easy_deal/features/login/presentation/views/login_view.dart';
import 'package:easy_deal/features/forgot_password/data/repos/forgot_password_repo_imple.dart';
import 'package:easy_deal/features/forgot_password/presentation/view_model/forgot_password_cubit.dart';
import 'package:easy_deal/features/forgot_password/presentation/views/forgot_password_view.dart';
import 'package:easy_deal/features/onbaording/presentation/views/onboarding_view.dart';
import 'package:easy_deal/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:easy_deal/features/register/presentation/views/register_view.dart';
import 'package:easy_deal/features/request_details/data/repos/request_repo_imple.dart';
import 'package:easy_deal/features/request_details/presentation/view_model/request_details_cubit.dart';
import 'package:easy_deal/features/search/presentation/views/search_view.dart';
import '../../features/about_us/presentation/views/about_us_view.dart';
import '../../features/assign_to_broker/data/repos/assign_to_broker_repo_imple.dart';
import '../../features/assign_to_broker/presentation/view_model/assign_to_broker_cubit.dart';
import '../../features/assign_to_broker/presentation/views/assign_to_broker_view.dart';
import '../../features/assign_to_broker/presentation/views/success_assign_view.dart';
import '../../features/broker_features/boker_data/data/repos/broker_data_repo_imple.dart';
import '../../features/broker_features/boker_data/presentation/view_model/broker_data_cubit.dart';
import '../../features/broker_features/boker_data/presentation/views/broker_data_view.dart';
import '../../features/broker_features/boker_data/presentation/views/send_reply_view.dart';
import '../../features/broker_features/broker_ads/data/repos/broker_ads_repo_imple.dart';
import '../../features/broker_features/broker_ads/presentation/view_model/broker_ads_cubit.dart';
import '../../features/broker_features/broker_ads/presentation/views/broker_ads_view.dart';
import '../../features/broker_features/broker_developers/presentation/views/broker_developers_view.dart';
import '../../features/broker_features/broker_home/data/repos/broker_home_repo_imple.dart';
import '../../features/broker_features/broker_home/presentation/view_model/broker_home_cubit.dart';
import '../../features/broker_features/broker_home/presentation/views/broker_home_view.dart';
import '../../features/broker_features/broker_maps/data/repos/broker_maps_repo_imple.dart';
import '../../features/broker_features/broker_maps/presentation/view_model/broker_maps_cubit.dart';
import '../../features/broker_features/broker_maps/presentation/views/broker_maps_view.dart';
import '../../features/category_units/presentation/view_model/category_units_cubit.dart';
import '../../features/category_units/presentation/views/category_units_view.dart';
import '../../features/contact_us/data/repos/contact_us_repo_imple.dart';
import '../../features/contact_us/presentation/view_model/contact_us_cubit.dart';
import '../../features/contact_us/presentation/views/contact_us_view.dart';
import '../../features/create_request/data/models/category_model.dart';
import '../../features/create_request/data/repos/create_request_repo_imple.dart';
import '../../features/create_request/presentation/view_model/create_request_cubit.dart';
import '../../features/create_request/presentation/views/create_request_view.dart';
import '../../features/create_request/presentation/views/create_request_by_category_view.dart';
import '../../features/edit_profile/presentation/views/edit_password_view.dart';
import '../../features/faqs/presentation/views/faqs_view.dart';
import '../../features/user_guide/presentation/views/user_guide_view.dart';
import '../../features/home/presentation/view_model/home_cubit.dart';
import '../../features/layout/data/repos/layout_repo_imple.dart';
import '../../features/notifications/data/repos/notifications_repo_imple.dart';
import '../../features/notifications/presentation/view_model/notifications_cubit.dart';
import '../../features/notifications/presentation/views/notifications_view.dart';
import '../../features/otp/presentation/views/otp_view.dart';
import '../../features/privacy_terms/presentation/views/privacy_terms_view.dart';
import '../../features/profile/presentation/views/profile_view.dart';
import '../../features/register/data/repos/register_repo_imple.dart';
import '../../features/register/presentation/view_model/register_cubit.dart';
import '../../features/report_issue/data/repos/report_issue_repo_imple.dart';
import '../../features/report_issue/presentation/view_model/report_issue_cubit.dart';
import '../../features/report_issue/presentation/views/report_issue_view.dart';
import '../../features/request_details/presentation/views/request_details_view.dart';
import '../../features/requests/data/repos/requests_repo_imple.dart';
import '../../features/requests/presentation/view_model/requests_cubit.dart';
import '../../features/requests/presentation/views/requests_view.dart';
import '../../features/search/data/repos/search_repo_imple.dart';
import '../../features/search/presentation/view_model/search_cubit.dart';
import '../../features/settings/data/repos/app_settings_repo_imple.dart';
import '../../features/settings/presentation/view_model/settings_cubit.dart';
import '../../features/settings/presentation/views/settings_view.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/success/presentation/views/success_view.dart';

import '../../features/unit_details/data/repos/unit_details_repo_imple.dart';
 import '../../features/unit_details/presentation/view_model/unit_details_cubit.dart';

import '../../features/unit_details/presentation/views/unit_details_view.dart';
import '../../features/upload_broker_doc/data/repos/upload_broker_doc_repo_imple.dart';
import '../../features/upload_broker_doc/presentation/view_model/upload_broker_doc_cubit.dart';
import '../../features/upload_broker_doc/presentation/views/upload_broker_doc_view.dart';
import '../../features/upload_broker_doc/presentation/views/broker_specialization_view.dart';
import '../../features/user_chat/data/repos/user_repo_imple.dart';
import '../../features/user_chat/presentation/view_model/user_chat_cubit.dart';
import '../../features/user_chat/presentation/views/user_chat_view.dart';
import '../../main_imports.dart';
import '../app_services/remote_services/service_locator.dart';

class AppRouter {


  Route? generateRoute(RouteSettings settings) {
    final arguments = settings.arguments;
    PageTransition transition<T extends Cubit<Object>>({
      required Widget screen,
      T? cubit,
      Object? arguments,
      PageTransitionType type = PageTransitionType.fade,
      Duration duration = const Duration(milliseconds: 200),
      Alignment alignment = Alignment.center,
    }) {
      final child = cubit != null
          ? BlocProvider<T>(create: (context) => cubit, child: screen)
          : screen;

      return PageTransition(
        child: child,
        type: type,
        duration: duration,
        alignment: alignment,
        settings: settings,
      );
    }

    switch (settings.name) {
      case Routes.splashView:
        return transition(screen: const SplashView());
      case Routes.loginView:
        return transition(
          screen: const LoginView(),
          cubit: LoginCubit(getIt.get<LoginRepoImpl>()),
        );
      case Routes.forgotPasswordView:
        return transition(
          screen: const ForgotPasswordView(),
          cubit: ForgotPasswordCubit(getIt.get<ForgotPasswordRepoImpl>()),
        );
      case Routes.layoutView:
        return transition(
          screen: const LayoutView(),
          cubit: LayoutCubit(getScreens(),getIt.get<LayoutRepoImpl>())..sendFcmToken(),
        );
      case Routes.editProfileView:
        return transition(
          screen: const EditProfileView(),
          cubit: EditProfileCubit(getIt.get<EditProfileRepoImpl>()),
        );
      case Routes.editEmailView:
        return transition(
          screen: EditEmailView(),
        );
      case Routes.editNameView:
        return transition(
          screen: const EditNameView(),
        );
      case Routes.notificationsView:
        return transition(
          screen: const NotificationsView(),
          cubit: NotificationsCubit(getIt.get<NotificationsRepoImpl>()),
        );
      case Routes.categoryUnitsView:
        final args = arguments as Map<String, dynamic>;
        return transition(
          screen: CategoryUnitsView(
            categoryName: args["categoryName"] as String,
          ),
          cubit: CategoryUnitsCubit(getIt.get<CategoryUnitsRepoImpl>()),
        );
      case Routes.searchView:
        return transition(
          screen: const SearchView(),
          cubit: SearchCubit(getIt.get<SearchRepoImpl>()),
        );
      case Routes.otpView:
        final args = arguments as Map<String, dynamic>;
        return transition(
          screen: OtpView(
            contact: args["contact"] as String? ?? '',
            isMobile: args["isMobile"] as bool? ?? false,
            selectIndex: args["selectIndex"] as int? ?? 0,
            name: args["name"] as String? ?? '',
            email: args["email"] as String? ?? '',
            role: args["role"] as String? ?? '',
            gender: args["gender"] as String? ?? '',
            password: args["password"] as String? ?? '',
            confirmPassword: args["confirmPassword"] as String? ?? '',
            phone: args["phone"] as String? ?? '',
          ),
          cubit: RegisterCubit(getIt.get<RegisterRepoImpl>()),
        );
      case Routes.editPasswordView:
        return transition(
          screen: EditPasswordView(),
        );
      case Routes.editMobileNumberView:
        return transition(
          screen: EditMobileNumberView(),
        );
      case Routes.aboutUsView:
        return transition(
          screen: const AboutUsView(),
        );
      case Routes.unitDetailsView:
        final args = arguments as Map<String, dynamic>;
        return transition(
          screen: UnitDetailsView(
             unitId: args["unitId"] as dynamic,
             gallery: args["gallery"] as List<dynamic>?,
           ),
          cubit: UnitDetailsCubit(getIt.get<UnitDetailsRepoImpl>())
            // الإعلان اللي المستخدم فتح الوحدة منه (currentAdvertiserId)
            ..currentAdvertiserId = args["advertiserId"]
            ..getUnitDetails(unitId: args["unitId"] as dynamic),
        );
      // case Routes.modelDetailsView:
      //   final args = arguments as Map<String, dynamic>;
      //   return transition(
      //     screen: ModelDetailsView(modelId: args["modelId"] as String),
      //     cubit: ModelDetailsCubit(getIt.get<ModelDetailsRepoImpl>())
      //       ..getModelDetails(modelId: args["modelId"] as String),
      //   );
      case Routes.userChatView:
        return transition(
          screen: const UserChatView(),
          cubit: UserChatCubit(getIt.get<UserChatRepoImpl>()),
        );
      case Routes.reportIssueView:
        return transition(
          screen: const ReportIssueView(),
          cubit: ReportIssueCubit(getIt.get<ReportIssueRepoImpl>()),
        );
      case Routes.privacyTermsView:
        return transition(
          screen: const PrivacyTermsView(),
        );
      case Routes.faqsView:
        return transition(
          // FAQsView provides (and loads) its own cubit.
          screen: const FAQsView(),
        );
      case Routes.userGuideView:
        return transition(
          screen: const UserGuideView(),
        );
      case Routes.contactUsView:
        return transition(
          screen: const ContactUsView(),
          cubit: ContactUsCubit(getIt.get<ContactUsRepoImpl>(),),
        );
      case Routes.appSettingsView:
        return transition(
          screen: const AppSettingsView(),
          cubit: AppSettingsCubit(getIt.get<AppSettingsRepoImpl>()),
        );
      case Routes.onBoardingView:
        return transition(screen: const OnboardingView());
      case Routes.registerView:
        return transition(
          screen: const RegisterView(),
          cubit: RegisterCubit(getIt.get<RegisterRepoImpl>()),
        );
      case Routes.successView:
        final args = arguments as Map<String, dynamic>;
        return transition(screen:   SuccessView(
          name: args["name"] as String,
          email: args["email"] as String,
          role: args["role"] as String,
          gender: args["gender"] as String,
          password: args["password"] as String,
          confirmPassword: args["confirmPassword"] as String,
          phone: args["phone"] as String,
          selectIndex: args["selectIndex"] as int? ?? 0,
        ));
      case Routes.uploadBrokerDocView:
        final args = arguments as Map<String, dynamic>;
        return transition(
          screen: UploadBrokerDocView(
            selectedIndex: args["selectIndex"] as int? ?? 0,
            name: args["name"] as String? ?? '',
            email: args["email"] as String? ?? '',
            password: args["password"] as String? ?? '',
            confirmPassword: args["confirmPassword"] as String? ?? '',
            gender: args["gender"] as String? ?? '',
            role: args["role"] as String? ?? '',
            phone: args["phone"] as String? ?? '',
          ),
          cubit: UploadBrokerDocCubit(getIt.get<UploadBrokerDocRepoImpl>()),
        );
      case Routes.brokerSpecializationView:
        final args = arguments as Map<String, dynamic>;
        return transition(
          screen: BrokerSpecializationView(
            selectedIndex: args["selectedIndex"] as int? ?? 0,
            name: args["name"] as String? ?? '',
            email: args["email"] as String? ?? '',
            password: args["password"] as String? ?? '',
            confirmPassword: args["confirmPassword"] as String? ?? '',
            gender: args["gender"] as String? ?? '',
            role: args["role"] as String? ?? '',
            phone: args["phone"] as String? ?? '',
            profileImagePath: args["profileImagePath"] as String?,
            areaId: args["areaId"] as int?,
            subAreaId: args["subAreaId"] as int?,
          ),
        );
      case Routes.createRequestView:
        return transition(
          screen: const CreateRequestView(),
          cubit: CreateRequestCubit(getIt.get<CreateRequestRepoImpl>()),
        );
      case Routes.addPropertyView:
        return transition(
          screen: const AddPropertyView(),
          cubit: AddPropertyCubit(getIt.get<AddPropertyRepoImpl>())..getCities(),
        );
      case Routes.createRequestByCategoryView:
        final args = arguments as Map<String, dynamic>;
        final createRequestCubit = args['cubit'] as CreateRequestCubit;
        final category = args['category'] as CategoryModel;

        return transition(
          screen: BlocProvider.value(
            value: createRequestCubit,
            child: CreateRequestByCategoryView(category: category),
          ),
        );
      case Routes.assignToBrokerView:
        return transition(
          screen: const AssignToBrokerView(),
          cubit: AssignToBrokerCubit(getIt.get<AssignToBrokerRepoImpl>()),
        );
      case Routes.successAssignView:
        return transition(screen: const SuccessAssignView());
      case Routes.requestDetailsView:
        final arguments = settings.arguments as Map<String, dynamic>;
        final requestId = arguments['requestId'] as int;
        // senderId بتاع صف الإسناد (من الطلبات المستلمة/المسندة) عشان
        // صلاحية عرض البيانات الحساسة
        final senderId = arguments['assignedBrokerSenderId'];
        // تاب يتفتح عليه مباشرة (من أكشنز كارت الطلب: الردود المستلمة/المرسلة)
        final initialTab = arguments['initialTab'] as RequestDetailsTab?;

        return transition(
          screen: RequestDetailsView(
            requestId: requestId,
            scrollToTabs: initialTab != null,
          ),
          cubit: RequestDetailsCubit(
            getIt.get<RequestDetailsRepoImpl>(),
          )
            ..assignedBrokerSenderId =
                senderId == null ? null : int.tryParse(senderId.toString())
            ..selectedTab = initialTab ?? RequestDetailsTab.overview
            ..requestDetails(requestId: requestId),
        );
      case Routes.brokerHomeView:
        return transition(
          screen: const BrokerHomeView(),
          cubit: BrokerHomeCubit(getIt.get<BrokerHomeRepoImpl>()),
        );
      case Routes.editAdvertisementAndPropertyDetailsView:
        final args = arguments as Map<String, dynamic>;
        final profileCubit = args['profileCubit'] as ProfileCubit;
        return transition(
          screen: BlocProvider.value(
            value: profileCubit,
            child: EditAdvertisementAndPropertyDetailsView(

            ),
          ),
        );
      case Routes.editRegistrationPapersView:
        final args = arguments as Map<String, dynamic>;
        final editProfileCubit = args['editProfileCubit'] as EditProfileCubit;

        return transition(
          screen: BlocProvider.value(
            value: editProfileCubit,
            child: const EditRegistrationPapersView(),
          ),
        );
      case Routes.brokerDevelopersView:
        return transition(
          screen: const BrokerDevelopersView(),
          // cubit: BrokerDevelopersCubit(getIt.get<BrokerDevelopersRepoImpl>()),
        );
      case Routes.brokerDataView:
        return transition(
          screen: const BrokerDataView(),
          cubit: BrokerDataCubit(getIt.get<BrokerDataRepoImpl>()),
        );
      case Routes.brokerAdsView:
        return transition(
          screen: const BrokerAdsView(),
          cubit: BrokerAdsCubit(getIt.get<BrokerAdsRepoImpl>()),
        );
      case Routes.brokerMapsView:
        return transition(
          screen: const BrokerMapsView(),
          cubit: BrokerMapsCubit(getIt.get<BrokerMapsRepoImpl>()),
        );
      case Routes.sendReplyView:
        return transition(
          screen: const SendReplyView(),
          cubit: BrokerDataCubit(getIt.get<BrokerDataRepoImpl>()),
        );
      default:
        return null;
    }
  }

  ///الـ AppRouter بيتبني قبل ما Cache يجهز فعليًا
  List<Widget> getScreens() {
    return [
      BlocProvider(
        create: (_) => HomeCubit(getIt.get<HomeRepoImpl>())
          ..getBestSellerUnitsInHome()
          ..getUnitTypes(),
        child: HomeView(),
      ),
      if (LayoutCubit.isBroker)
      BlocProvider(
              create: (_) => BrokerHomeCubit(getIt.get<BrokerHomeRepoImpl>()),
              child: BrokerHomeView(),
            ),
      BlocProvider(
        create: (context) => SearchCubit(getIt.get<SearchRepoImpl>())
          ..getAllUnits()
          ..getAllCities(),
        child: SearchView(),
      ),
      BlocProvider(
        // من غير fetch هنا: الشاشة بتتبني قبل ما البروفايل يجهز، والنداء
        // بيتعمل من RequestsView أول ما الـ userId يبقى متاح.
        create: (context) => RequestsCubit(
          getIt.get<RequestsRepoImpl>(),
          getIt.get<RequestDetailsRepoImpl>(),
        ),
        child: RequestsView(),
      ),
      // BlocProvider(
      //   create: (context) => ChatsCubit(getIt.get<ChatsRepoImpl>()),
      //   child: ChatsView(),
      // ),
      ProfileView(),
    ];
  }

  AppRouter( );
}
