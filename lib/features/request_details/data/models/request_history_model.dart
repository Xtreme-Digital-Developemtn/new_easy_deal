/// حدث واحد في سجل الطلب — `GET requests/history/{requestId}` بيرجّع
/// `{ data: [ { status, description, createdAt, numberOfReplies } ] }`.
///
/// `status` واحدة من: `Create` / `Assign` / `Update_status` / `Reply`.
class RequestHistoryItem {
  const RequestHistoryItem({
    this.status,
    this.description,
    this.createdAt,
    this.numberOfReplies,
  });

  final String? status;
  final String? description;
  final String? createdAt;
  final int? numberOfReplies;

  factory RequestHistoryItem.fromJson(Map<dynamic, dynamic> json) {
    final replies = json['numberOfReplies'];
    return RequestHistoryItem(
      status: json['status']?.toString(),
      description: json['description']?.toString(),
      createdAt: json['createdAt']?.toString(),
      numberOfReplies: replies is int
          ? replies
          : int.tryParse(replies?.toString() ?? ''),
    );
  }

  /// بيقبل الريسبونس كله، ويرجّع ليستة فاضية لو `data` مش ليستة
  static List<RequestHistoryItem> listFromResponse(dynamic response) {
    final data = response is Map ? response['data'] : null;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map(RequestHistoryItem.fromJson)
        .toList(growable: false);
  }
}
