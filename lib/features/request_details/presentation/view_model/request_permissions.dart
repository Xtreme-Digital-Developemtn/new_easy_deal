import 'package:easy_localization/easy_localization.dart';

import '../../../../core/utils/app_consts/session_cache.dart';
import '../../../../lang/lang_keys.dart';
import '../../../requests/data/config/request_rules.dart';
import '../../data/models/request_details_model.dart';
import 'request_details_base.dart';
import 'request_details_types.dart';

/// متغيرات الصلاحيات (render-request.component في الويب) وبيانات المرسل.
/// الـ role والـ type والـ status بتتقارن بعد lowercase زي ما الدليل بيقول.
mixin RequestPermissions on RequestDetailsBase {
  Data? get _data => requestDetailsModel?.data;

  String get _status => RequestRules.normalize(_data?.status);

  /// عناصر الإسناد الصالحة بس من `assignedBrokers`
  Iterable<Map> get _assignments =>
      (_data?.assignedBrokers ?? const []).whereType<Map>();

  bool get isBroker => SessionCache.isBroker;
  bool get isClient => RequestRules.isClient(SessionCache.role);

  /// المستخدم الحالي هو صاحب الطلب (`user.id == request.user.id`)
  bool get isOwner {
    final ownerId = _data?.user?.id;
    return ownerId != null && ownerId == SessionCache.userId;
  }

  /// `canReply = !isOwner`
  bool get canReply => !isOwner;

  /// طلبات البيع والتأجير (sell / rent_out) مفيهاش ردود ولا توصيات
  bool get isSellType => RequestRules.isSellType(_data?.type);

  bool get isFinished => _status == 'finished';

  /// زرار "طلب منتهي": صاحب الطلب والحالة new أو in_processing
  bool get canFinishRequest =>
      isOwner && (_status == 'new' || _status == 'in_processing');

  /// زرار "بدء المعالجة": وسيط والحالة new
  bool get canStartProcessing => isBroker && _status == 'new';

  /// زرار واتساب صاحب الطلب: وسيط ومش صاحب الطلب
  bool get canWhatsAppOwner => isBroker && canReply;

  /// "إرسال لوسطاء" ظاهر دايماً، لكن الطلب المنتهي ممنوع يتبعت
  bool get canNavigateToAssign => !isFinished;

  /// نفس shouldHideMakeUnitButton() في الويب:
  /// 1. صاحب الطلب: الزرار يظهر.
  /// 2. فيه إسناد role بتاعه broker و senderId بتاعه مش المستخدم الحالي: يختفي.
  /// 3. request.receiverRole == broker: يختفي.
  /// 4. غير كده: يظهر.
  /// يعني الوسيط يحفظ الطلب كوحدة بس لو العميل بعته له مباشرة.
  bool get shouldHideMakeUnitButton {
    if (isOwner) return false;
    final currentUserId = SessionCache.userId;
    final hasOtherBrokerSender = _assignments.any(
      (entry) =>
          RequestRules.isBroker(entry['role']) &&
          parseId(entry['senderId']) != currentUserId,
    );
    return hasOtherBrokerSender || RequestRules.isBroker(_data?.receiverRole);
  }

  /// "حفظ في العقارات المباشرة": وسيط + نوع الطلب sell/rent_out + صاحب الطلب
  /// client + shouldHideMakeUnitButton() = false
  bool get canMakeUnit =>
      isBroker &&
      isSellType &&
      RequestRules.isClient(_data?.user?.role) &&
      !shouldHideMakeUnitButton;

  /// البيانات الحساسة الخمسة (اسم وتليفون المالك، رقم العقار، رقم الوحدة،
  /// العنوان التفصيلي) بتظهر لشخصين بس — نفس canViewSensitiveAttributes في
  /// request-overview.component.ts على الويب، وبنفس الترتيب:
  /// 1. مفيش طلب أو مفيش مستخدم مسجل دخول: تختفي.
  /// 2. المستخدم هو صاحب الطلب: تظهر.
  /// 3. صاحب الطلب client والصف اللي اتفتح منه الطلب هو الطلب اللي العميل
  ///    نفسه بعته للوسيط (assignedBrokerSenderId == request.user.id): تظهر.
  /// 4. أي حالة تانية: تختفي.
  bool get canViewSensitiveAttributes {
    final requestUser = _data?.user;
    if (requestUser == null || SessionCache.userId == null) return false;
    if (isOwner) return true;
    return requestUser.id != null &&
        RequestRules.isClient(requestUser.role) &&
        assignedBrokerSenderId == requestUser.id;
  }

  /// بيانات المرسل في كارت الاسم والتليفون (نفس getSender() في الويب):
  /// 1. لو فيه assignedBrokerSenderId: عنصر assignedBrokers اللي senderId
  ///    بتاعه يساوي القيمة دي.
  /// 2. لو المستخدم هو صاحب الطلب: اسمه وتليفونه هو.
  /// 3. غير كده: عنصر assignedBrokers اللي brokerId بتاعه يساوي brokerId
  ///    المستخدم الحالي.
  /// `null` لو مفيش عنصر مطابق (الاسم والتليفون بيظهروا "غير متوفر").
  RequestSender? get sender {
    final data = _data;
    if (data == null) return null;

    if (assignedBrokerSenderId != null) {
      return _senderFromAssignment('senderId', assignedBrokerSenderId!);
    }
    if (isOwner) {
      return RequestSender(
        name: data.user?.name,
        phone: data.user?.phone,
        role: data.user?.role,
      );
    }
    final currentBrokerId = SessionCache.brokerId;
    if (currentBrokerId == null) return null;
    return _senderFromAssignment('brokerId', currentBrokerId);
  }

  /// أول عنصر إسناد قيمة [idKey] فيه بتساوي [id]
  RequestSender? _senderFromAssignment(String idKey, int id) {
    final entry = _assignments
        .where((e) => parseId(e[idKey]) == id)
        .firstOrNull;
    if (entry == null) return null;
    return RequestSender(
      name: entry['name']?.toString(),
      phone: entry['phone']?.toString(),
      role: entry['role']?.toString(),
      senderId: parseId(entry['senderId']),
    );
  }

  /// لابل كارت الاسم بيتغير على حسب role المرسل
  String get requestUserNameLabel {
    final role = sender?.role;
    if (RequestRules.isClient(role)) return LangKeys.clientName.tr();
    if (RequestRules.isBroker(role)) return LangKeys.brokerName.tr();
    return LangKeys.genericName.tr();
  }
}
