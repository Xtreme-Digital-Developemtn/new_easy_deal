import 'json_read.dart';

/// الوسيط صاحب الوحدة.
///
/// ⚠️ [id] المحفوظ في الـAPI هو في الحقيقة **user id** مش broker id،
/// فالمقارنة بيه بتبقى مع `CurrentUser.id` مش `CurrentUser.brokerId`.
class Broker {
  const Broker({this.id, this.name, this.phone});

  final int? id;
  final String? name;
  final String? phone;

  factory Broker.fromJson(Map<String, dynamic> json) => Broker(
    id: JsonRead.integer(json, 'id'),
    name: JsonRead.text(json, 'name') ?? JsonRead.text(json, 'fullName'),
    phone: JsonRead.text(json, 'phone'),
  );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone};
}
