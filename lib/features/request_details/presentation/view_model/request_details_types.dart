import '../../data/models/replies_model.dart';

/// تابات شاشة الطلب بنفس ترتيب الويب
enum RequestDetailsTab {
  overview,
  recommendations,
  history,
  replies,
  pendingReplies,
}

/// المرسل اللي بيتعرض في كارت الاسم والتليفون في رأس صفحة الطلب
class RequestSender {
  const RequestSender({this.name, this.phone, this.role, this.senderId});

  final String? name;
  final String? phone;
  final String? role;

  /// `senderId` بتاع عنصر الإسناد — بيتبعت مع الرد من تاب التوصيات.
  /// `null` لما المرسل هو صاحب الطلب نفسه (مش عنصر إسناد).
  final int? senderId;
}

/// صف واحد في جداول الردود/المعلقة/التوصيات: وحدة + الرد اللي هي جواه
class ReplyUnitRow {
  const ReplyUnitRow({required this.unit, this.unitId, this.reply});

  /// الـjson الخام للوحدة
  final Map<String, dynamic> unit;
  final int? unitId;

  /// الرد (في تاب "الردود" بس): اسم وتليفون الوسيط، userId، id الرد
  final ReplyData? reply;
}
