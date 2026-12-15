import '../../data/models/all_request_model.dart';

/// الكروت الظاهرة من صفحة واحدة راجعة من السيرفر (بعد الفلترة المحلية).
class VisibleRequests {
  const VisibleRequests(this.items, [this.receiverNames = const []]);

  final List<RequestItem> items;

  /// اسم الوسيط المستلم لكل كارت بنفس الترتيب — لتاب «بواسطتي» بس.
  final List<String?> receiverNames;
}

/// حالة تاب واحد من تابات الطلبات (بواسطتي / المرسلة / المستلمة).
class RequestsTabData {
  List<RequestItem> items = [];
  List<String?> receiverNames = [];

  /// ريسبونس أول صفحة زي ما رجع من السيرفر.
  AllRequestModel? model;

  /// عدد العناصر الخام اللي اتحمّلت (مش عدد الكروت الظاهرة)، لأن الصفحات
  /// بتتحسب على داتا السيرفر قبل الفلترة المحلية.
  int offset = 0;
  bool hasMore = true;

  /// بيفضّي القايمة قبل التحميل من الأول. [model] بيفضل لحد ما ييجي الجديد.
  void reset() {
    items = [];
    receiverNames = [];
    offset = 0;
    hasMore = true;
  }

  void setFirstPage(AllRequestModel page, VisibleRequests visible) {
    model = page;
    reset();
    addPage(page, visible);
  }

  void addPage(AllRequestModel page, VisibleRequests visible) {
    items = [...items, ...visible.items];
    receiverNames = [...receiverNames, ...visible.receiverNames];
    offset += page.data.data.length;
    hasMore = offset < (toIntOrNull(page.data.count) ?? 0);
  }

  static int? toIntOrNull(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return num.tryParse(value.toString())?.toInt();
  }
}
