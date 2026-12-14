import 'package:easy_deal/features/request_details/data/models/make_unit_model.dart';
import 'package:easy_deal/features/request_details/data/models/recommended_model.dart';
import 'package:easy_deal/features/request_details/data/models/replies_model.dart';
import 'package:easy_deal/features/request_details/data/models/request_details_model.dart';
import 'package:easy_deal/features/request_details/data/models/sent_responses_model.dart';
import 'package:easy_deal/features/request_details/data/models/update_status_model.dart';

abstract class RequestDetailsStates {}

class RequestDetailsInitState extends RequestDetailsStates {}

class GetRequestDetailsLoadingState extends RequestDetailsStates {}

class GetRequestDetailsErrorState extends RequestDetailsStates {
  final String error;
  GetRequestDetailsErrorState(this.error);
}

class GetRequestDetailsSuccessState extends RequestDetailsStates {
  final RequestDetailsModel requestDetailsModel;
  GetRequestDetailsSuccessState(this.requestDetailsModel);
}

class RequestDetailsChangeTabState extends RequestDetailsStates {}

class UpdateRequestStatusLoadingState extends RequestDetailsStates {}

class UpdateRequestStatusSuccessState extends RequestDetailsStates {
  final UpdateStatusModel model;
  UpdateRequestStatusSuccessState(this.model);
}

class UpdateRequestStatusErrorState extends RequestDetailsStates {
  final String error;
  UpdateRequestStatusErrorState(this.error);
}

// Make unit (حفظ في العقارات المباشرة) states
class MakeUnitLoadingState extends RequestDetailsStates {}

class MakeUnitSuccessState extends RequestDetailsStates {
  final MakeUnitModel model;
  MakeUnitSuccessState(this.model);
}

class MakeUnitErrorState extends RequestDetailsStates {
  final String error;
  MakeUnitErrorState(this.error);
}

// Sent Responses pagination states
class GetSentResponsesLoadingState extends RequestDetailsStates {}

class GetSentResponsesSuccessState extends RequestDetailsStates {
  final SentResponsesModel model;
  GetSentResponsesSuccessState(this.model);
}

class GetSentResponsesErrorState extends RequestDetailsStates {
  final String error;
  GetSentResponsesErrorState(this.error);
}

class GetSentResponsesLoadMoreLoadingState extends RequestDetailsStates {}

class GetSentResponsesLoadMoreSuccessState extends RequestDetailsStates {
  final SentResponsesModel model;
  GetSentResponsesLoadMoreSuccessState(this.model);
}

class GetSentResponsesLoadMoreErrorState extends RequestDetailsStates {
  final String error;
  GetSentResponsesLoadMoreErrorState(this.error);
}

// Replies (request/replies) pagination states - نفس النمط بنفس الباجينيشن
class GetRepliesLoadingState extends RequestDetailsStates {}

class GetRepliesSuccessState extends RequestDetailsStates {
  final RepliesModel model;
  GetRepliesSuccessState(this.model);
}

class GetRepliesErrorState extends RequestDetailsStates {
  final String error;
  GetRepliesErrorState(this.error);
}

class GetRepliesLoadMoreLoadingState extends RequestDetailsStates {}

class GetRepliesLoadMoreSuccessState extends RequestDetailsStates {
  final RepliesModel model;
  GetRepliesLoadMoreSuccessState(this.model);
}

class GetRepliesLoadMoreErrorState extends RequestDetailsStates {
  final String error;
  GetRepliesLoadMoreErrorState(this.error);
}

// Recommended (requests/recommend/units) pagination states - نفس الطريقة
class GetRecommendedLoadingState extends RequestDetailsStates {}

class GetRecommendedSuccessState extends RequestDetailsStates {
  final RecommendedModel model;
  GetRecommendedSuccessState(this.model);
}

class GetRecommendedErrorState extends RequestDetailsStates {
  final String error;
  GetRecommendedErrorState(this.error);
}

class GetRecommendedLoadMoreLoadingState extends RequestDetailsStates {}

class GetRecommendedLoadMoreSuccessState extends RequestDetailsStates {
  final RecommendedModel model;
  GetRecommendedLoadMoreSuccessState(this.model);
}

class GetRecommendedLoadMoreErrorState extends RequestDetailsStates {
  final String error;
  GetRecommendedLoadMoreErrorState(this.error);
}

// ================= Request History (requests/history/{id}) =================
class GetRequestHistoryLoadingState extends RequestDetailsStates {}

class GetRequestHistorySuccessState extends RequestDetailsStates {}

class GetRequestHistoryErrorState extends RequestDetailsStates {
  final String error;
  GetRequestHistoryErrorState(this.error);
}

/// تحذير من غير ما الشاشة تتبني تاني (زي إرسال طلب منتهي لوسطاء)
class RequestDetailsWarningState extends RequestDetailsStates {
  final String message;
  RequestDetailsWarningState(this.message);
}

// ================= الرد على الطلب (الردود / التوصيات) =================
/// اتغير فلتر أو اختيار في جداول الردود/المعلقة/التوصيات
class ReplyUnitsChangedState extends RequestDetailsStates {}

class SendReplyLoadingState extends RequestDetailsStates {}

/// نجاح أكشن (رد / أرشفة / تقييم) — رسالة toast
class RequestDetailsActionSuccessState extends RequestDetailsStates {
  final String message;
  RequestDetailsActionSuccessState(this.message);
}

/// فشل أكشن — رسالة toast
class RequestDetailsActionErrorState extends RequestDetailsStates {
  final String message;
  RequestDetailsActionErrorState(this.message);
}

/// "تم التعامل" نجح: الطلب بقى finished ولازم تتفتح نافذة تقييم الوسيط
class ShowRateBrokerState extends RequestDetailsStates {
  final int brokerId;
  ShowRateBrokerState(this.brokerId);
}

/// "إنشاء طلب" من وحدة نجح: افتح شاشة الإسناد للطلب الجديد
class OpenAssignForNewRequestState extends RequestDetailsStates {
  final int requestId;
  OpenAssignForNewRequestState(this.requestId);
}
