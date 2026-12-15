import '../../../../../main_imports.dart';
import '../../config/request_details_style.dart';

/// الخانة اللي ملهاش قيمة
const String emptyCellText = '-';

/// القيمة، أو "-" لو فاضية
String orDash(String? value) =>
    value == null || value.trim().isEmpty ? emptyCellText : value;

/// ألوان مربع القيمة: خلفية فاتحة + لون غامق للكلام من نفس الدرجة
class ReplyChipColors {
  const ReplyChipColors._(this.background, this.foreground);

  final Color background;
  final Color foreground;

  static const _palette = [
    ReplyChipColors._(Color(0xffE8EAF6), Color(0xff202477)), // أزرق
    ReplyChipColors._(Color(0xffE3F2FD), Color(0xff0D47A1)), // سماوي
    ReplyChipColors._(Color(0xffE8F5E9), Color(0xff1B5E20)), // أخضر
    ReplyChipColors._(Color(0xffFFF3E0), Color(0xffE65100)), // برتقالي
    ReplyChipColors._(Color(0xffF3E5F5), Color(0xff6A1B9A)), // بنفسجي
    ReplyChipColors._(Color(0xffE0F2F1), Color(0xff00695C)), // تركواز
    ReplyChipColors._(Color(0xffFCE4EC), Color(0xffAD1457)), // وردي
    ReplyChipColors._(Color(0xffFFFDE7), Color(0xff8D6E00)), // أصفر
  ];

  /// لون العمود رقم [columnIndex]: بيلف على الألوان بالترتيب، فالأعمدة اللي
  /// جنب بعض ألوانها مختلفة.
  static ReplyChipColors forColumn(int columnIndex) =>
      _palette[columnIndex % _palette.length];
}

/// خانة نص عادية في الجدول
class ReplyTextCell extends StatelessWidget {
  const ReplyTextCell(this.text, {super.key});

  /// خانة فاضية
  const ReplyTextCell.empty({super.key}) : text = emptyCellText;

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    child: Text(
      text,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: RequestDetailsColors.bodyText,
      ),
    ),
  );
}

/// خانة قيمتها جوه مربع بلون العمود [columnIndex]، ولو فيه [onTap] بيبقى
/// زرار (زي الصور). "-" بيفضل نص عادي.
class ReplyChipCell extends StatelessWidget {
  const ReplyChipCell(
    this.text, {
    super.key,
    required this.columnIndex,
    this.icon,
    this.onTap,
  });

  final String text;
  final int columnIndex;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (text == emptyCellText) return const ReplyTextCell.empty();

    final colors = ReplyChipColors.forColumn(columnIndex);
    final radius = BorderRadius.circular(8);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Material(
          color: colors.background,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 15, color: colors.foreground),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      text,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// حالة الوحدة: مباع / متاح / جديد / محجوز بألوان الويب
class UnitStatusCell extends StatelessWidget {
  const UnitStatusCell({super.key, required this.status, required this.text});

  /// الحالة الخام من الـAPI
  final dynamic status;

  /// الحالة المترجمة
  final String text;

  Color get _color => switch (status?.toString()) {
    'sold' => const Color(0xffF1416C),
    'available' => const Color(0xff3E97FF),
    'new' => const Color(0xff50CD89),
    'reserved' => const Color(0xff7239EA),
    _ => RequestDetailsColors.muted,
  };

  @override
  Widget build(BuildContext context) {
    if (text == emptyCellText) return const ReplyTextCell.empty();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: _color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: _color,
          ),
        ),
      ),
    );
  }
}
