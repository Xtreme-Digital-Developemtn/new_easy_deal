import 'json_read.dart';
import 'unit.dart';

/// الردود مجمّعة حسب الوسيط: كل مجموعة = وسيط واحد والوحدات اللي بعتها.
class ReplyGroup {
  const ReplyGroup({
    this.brokerId,
    this.brokerName,
    this.brokerPhone,
    this.userId,
    this.replyId,
    this.units = const [],
  });

  final int? brokerId;
  final String? brokerName;
  final String? brokerPhone;

  /// الـuser id بتاع الوسيط — بيُستخدم لفتح المحادثة، ومش هو [brokerId].
  final int? userId;

  final int? replyId;
  final List<Unit> units;

  factory ReplyGroup.fromJson(Map<String, dynamic> json) => ReplyGroup(
    brokerId: JsonRead.integer(json, 'brokerId'),
    brokerName: JsonRead.text(json, 'brokerName'),
    brokerPhone: JsonRead.text(json, 'brokerPhone'),
    userId: JsonRead.integer(json, 'userId'),
    replyId: JsonRead.integer(json, 'replyId'),
    units: JsonRead.maps(
      json,
      'units',
    ).map(Unit.fromJson).toList(growable: false),
  );

  ReplyGroup copyWith({
    int? brokerId,
    String? brokerName,
    String? brokerPhone,
    int? userId,
    int? replyId,
    List<Unit>? units,
  }) => ReplyGroup(
    brokerId: brokerId ?? this.brokerId,
    brokerName: brokerName ?? this.brokerName,
    brokerPhone: brokerPhone ?? this.brokerPhone,
    userId: userId ?? this.userId,
    replyId: replyId ?? this.replyId,
    units: units ?? this.units,
  );
}
