import '../models/reply_group.dart';

/// حالة الطلب نفسه زي ما هي **من السيرفر**.
///
/// ⚠️ [dealDone] لازم ييجي من السيرفر: في النسخة الأصلية كان فلاج في
/// الذاكرة بس، فكان بيرجع بعد أي refresh ويظهر زرار «إتمام الطلب» تاني
/// لطلب متم خلاص.
class RequestInfo {
  const RequestInfo({required this.id, this.ownerId, this.dealDone = false});

  final int id;

  /// صاحب الطلب — محدش بيرد على طلبه.
  final int? ownerId;

  final bool dealDone;

  RequestInfo copyWith({int? id, int? ownerId, bool? dealDone}) => RequestInfo(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    dealDone: dealDone ?? this.dealDone,
  );
}

/// الردود + حالة الطلب في رحلة واحدة، عشان الشاشة ما تقيّمش إظهار زرار
/// «الرد» قبل ما بيانات الطلب توصل.
class RepliesPayload {
  const RepliesPayload({required this.groups, required this.request});

  final List<ReplyGroup> groups;
  final RequestInfo request;
}

/// خطأ تجاوز حد الباكدج — ليه رسالة خاصة بتتضمن تاريخ التجديد.
class PackageLimitException implements Exception {
  const PackageLimitException({this.renewalDate, this.message});

  final String? renewalDate;
  final String? message;

  @override
  String toString() => 'PackageLimitException($renewalDate)';
}

/// مصدر بيانات شاشتي الردود. الـcubit بيتعامل مع الـinterface ده بس،
/// فالمنطق كله قابل للاختبار من غير شبكة.
abstract class RequestRepliesRepo {
  Future<RepliesPayload> fetchReplies({required int requestId});

  Future<void> sendReply({required int requestId, required List<int> unitIds});

  /// بيتم الطلب على السيرفر وبيرجّع حالة الطلب الجديدة.
  Future<RequestInfo> completeDeal({required int requestId});

  Future<void> archiveReply({required int requestId, required int unitId});
}
