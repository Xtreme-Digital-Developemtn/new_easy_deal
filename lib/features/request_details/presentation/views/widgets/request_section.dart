import '../../../../../main_imports.dart';
import '../../../data/config/recommended_fields.dart';
import '../../config/request_details_style.dart';

class RequestSection extends StatelessWidget {
  const RequestSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: RequestDetailsColors.navy,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Divider(color: RequestDetailsColors.divider, thickness: 1),
            ),
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

/// بيبني صف واحد لو القيمة صالحة للعرض، وبيرجّع `null` لو الحقل لازم يختفي
/// بالكامل. الـ`InfoCard` بيفلتر الـnulls فمفيش مسافة ولا Divider فاضي.
Widget? optionalInfoRow({required String title, required String? value}) =>
    value == null ? null : InfoRow(title: title, value: value);

/// صف لكل حقل من [fields] بقيمته من الـjson الخام ([raw])، والحقل الفاضي
/// مكانه `null`.
List<Widget?> fieldRows(
  BuildContext context,
  Map<String, dynamic>? raw,
  List<RecommendedField> fields,
) => [
  for (final field in fields)
    optionalInfoRow(
      title: field.label,
      value: RecommendedFields.display(context, raw, field),
    ),
];

/// `true` لو فيه صف واحد على الأقل لسه ظاهر في القسم.
bool hasVisibleRows(List<Widget?> rows) => rows.any((row) => row != null);

class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.children});

  /// ممكن تحتوي على `null` للصفوف المخفية، والـwidget بيستبعدها.
  final List<Widget?> children;

  @override
  Widget build(BuildContext context) {
    final visible = children.whereType<Widget>().toList();
    if (visible.isEmpty) return const SizedBox.shrink();
    return InfoCardFrame(child: Column(children: visible));
  }
}

/// إطار الكارت الأبيض بتاع الأقسام
class InfoCardFrame extends StatelessWidget {
  const InfoCardFrame({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: RequestDetailsColors.border),
      ),
      child: child,
    );
  }
}

/// إطار أي صف جوه [InfoCard]: مسافة داخلية وخط تحته
class InfoRowFrame extends StatelessWidget {
  const InfoRowFrame({
    super.key,
    required this.child,
    this.verticalPadding = 14,
  });

  final Widget child;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: verticalPadding),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: RequestDetailsColors.border)),
      ),
      child: child,
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return InfoRowFrame(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(title, style: RequestDetailsStyles.rowLabel)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: RequestDetailsStyles.rowValue,
            ),
          ),
        ],
      ),
    );
  }
}
