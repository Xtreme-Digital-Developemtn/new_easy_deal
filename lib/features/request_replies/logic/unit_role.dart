import '../models/current_user.dart';
import '../models/reply_log_entry.dart';
import '../models/unit.dart';

/// دور المستخدم الحالي بالنسبة لوحدة معيّنة. بيتحسب مرة واحدة لكل وحدة
/// (مش جوه `build`) وعليه بيتحدد إيه اللي يظهر من بياناتها.
enum UnitRole {
  /// الوحدة بتاعته هو — يشوف كل حاجة.
  owner,

  /// الوحدة اتبعتت **له** على الطلب ده.
  receiver,

  /// هو اللي بعت الوحدة لحد تاني.
  sender,

  /// لا دخل له بالوحدة.
  outsider,
}

/// الدور بالنسبة للوحدة [unit] على الطلب [requestId].
///
/// ⚠️ `unit.broker` ممكن تكون `null` بالكامل (وحدة مطوّر)، فكل وصول
/// متداخل هنا بـ`?.` — غير كده الاستثناء بيفضّي الصف كله.
///
/// ملاحظة مهمة: `broker.id` المحفوظ في الـAPI هو في الحقيقة **user id**،
/// فبنقارنه بـ`me.id` مش بـ`me.brokerId`.
UnitRole resolveUnitRole(Unit unit, CurrentUser me, int requestId) {
  final brokerUserId = unit.broker?.id;
  if (brokerUserId != null && brokerUserId == me.id) return UnitRole.owner;

  if (receivedEntry(unit, me, requestId) != null) return UnitRole.receiver;

  final sentByMe = unit.replyLog.any(
    (log) => log.senderId != null && log.senderId == me.id,
  );
  if (sentByMe) return UnitRole.sender;

  return UnitRole.outsider;
}

/// سجل الاستلام بتاع المستخدم الحالي على الطلب ده، أو `null`.
///
/// منه بناخد اسم ورقم **الطرف اللي بعتلي** — هو ده اللي هتعامل معاه،
/// مش مالك الوحدة.
ReplyLogEntry? receivedEntry(Unit unit, CurrentUser me, int requestId) {
  for (final log in unit.replyLog) {
    if (log.receiverId == me.id && log.requestId == requestId) return log;
  }
  return null;
}

/// وحدة مطوّر: مفيش وسيط مالك ولها `modelCode`.
bool isDeveloperUnit(Unit unit) =>
    unit.broker?.id == null && unit.modelCode != null;
