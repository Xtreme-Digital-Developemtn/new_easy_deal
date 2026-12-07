/// المستخدم الحالي زي ما هو محفوظ بعد تسجيل الدخول.
class CurrentUser {
  const CurrentUser({
    required this.id,
    required this.name,
    required this.role,
    this.phone,
    this.brokerId,
  });

  final int id;
  final String name;
  final String? phone;

  /// الدور زي ما جه من الـAPI — ممكن ييجي بأي حالة أحرف (`Broker`,
  /// `CLIENT`, `developer`). استخدم [normalizedRole] في أي مقارنة.
  final String role;

  final int? brokerId;

  /// الدور بحالة أحرف موحّدة. أي مقارنة بالدور لازم تمرّ من هنا، وإلا
  /// `'Broker'` مش هيساوي `'broker'` وتتسرّب بيانات.
  String get normalizedRole => role.trim().toLowerCase();

  CurrentUser copyWith({
    int? id,
    String? name,
    String? phone,
    String? role,
    int? brokerId,
  }) => CurrentUser(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    role: role ?? this.role,
    brokerId: brokerId ?? this.brokerId,
  );
}
