import '../../../../main_imports.dart';
import '../../data/models/request_details_model.dart';
import '../../data/repos/request_repo.dart';
import 'request_details_states.dart';

/// البيانات المشتركة بين كل أجزاء كيوبت تفاصيل الطلب. كل جزء في mixin لوحده:
/// الصلاحيات، تحميل القوايم، الجداول، حالة الطلب، والرد.
abstract class RequestDetailsBase extends Cubit<RequestDetailsStates> {
  RequestDetailsBase(this.requestDetailsRepo)
    : super(RequestDetailsInitState());

  final RequestDetailsRepo requestDetailsRepo;

  RequestDetailsModel? requestDetailsModel;

  /// `senderId` بتاع صف الإسناد اللي الوسيط فتح منه الطلب (من جدول الطلبات
  /// المستلمة أو المسندة). `null` لو الطلب اتفتح من مكان تاني.
  int? assignedBrokerSenderId;

  /// رسالة toast بنجاح أكشن
  @protected
  void emitActionSuccess(String message) =>
      emit(RequestDetailsActionSuccessState(message));

  /// رسالة toast بفشل أكشن
  @protected
  void emitActionError(String message) =>
      emit(RequestDetailsActionErrorState(message));

  /// الـids بتوصل من الـAPI أرقام أو نصوص
  @protected
  int? parseId(dynamic value) => int.tryParse(value?.toString() ?? '');
}
