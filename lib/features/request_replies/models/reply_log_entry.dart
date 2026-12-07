import 'json_read.dart';

/// سجل واحد في سلسلة إرسال الوحدة: مين بعتها لمين على أي طلب.
///
/// منها بنعرف دور المستخدم الحالي بالنسبة للوحدة (مُرسِل / مُستلِم)،
/// وبالتالي بيانات مين نعرضها له في عمودي الاسم والرقم.
class ReplyLogEntry {
  const ReplyLogEntry({
    this.replyId,
    this.unitId,
    this.senderId,
    this.receiverId,
    this.requestId,
    this.senderName,
    this.senderPhone,
    this.receiverName,
    this.receiverPhone,
  });

  final int? replyId;
  final String? unitId;
  final int? senderId;
  final int? receiverId;
  final int? requestId;
  final String? senderName;
  final String? senderPhone;
  final String? receiverName;
  final String? receiverPhone;

  factory ReplyLogEntry.fromJson(Map<String, dynamic> json) => ReplyLogEntry(
    replyId: JsonRead.integer(json, 'replyId'),
    unitId: JsonRead.text(json, 'unitId'),
    senderId: JsonRead.integer(json, 'senderId'),
    receiverId: JsonRead.integer(json, 'receiverId'),
    requestId: JsonRead.integer(json, 'requestId'),
    senderName: JsonRead.text(json, 'senderName'),
    senderPhone: JsonRead.text(json, 'senderPhone'),
    receiverName: JsonRead.text(json, 'receiverName'),
    receiverPhone: JsonRead.text(json, 'receiverPhone'),
  );

  Map<String, dynamic> toJson() => {
    'reply_id': replyId,
    'unit_id': unitId,
    'sender_id': senderId,
    'receiver_id': receiverId,
    'request_id': requestId,
    'sender_name': senderName,
    'sender_phone': senderPhone,
    'receiver_name': receiverName,
    'receiver_phone': receiverPhone,
  };
}
