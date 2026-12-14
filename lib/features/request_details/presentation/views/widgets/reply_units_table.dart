import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/shared_widgets/unit_gallery_dialog.dart';
import '../../../../../main_imports.dart';
import '../../../data/config/recommended_fields.dart';
import '../../../data/config/reply_table_columns.dart';
import '../../../data/config/reply_units_logic.dart';
import '../../../data/models/recommended_model.dart';
import '../../view_model/request_details_cubit.dart';
import 'recommended_unit_sheet.dart';

/// عمود إضافي جنب أعمدة البيانات (اسم الوسيط، تواصل، تم التعامل، خيارات...)
class ReplyExtraColumn {
  const ReplyExtraColumn({
    required this.title,
    required this.cell,
    this.width = 130,
  });

  final String title;
  final double width;
  final Widget Function(BuildContext context, ReplyUnitRow row) cell;
}

/// جدول وحدات بأعمدة ديناميكية: [columns] هي مفاتيح الحقول اللي ظاهرة
/// (الكيوبت بيحسبها بـ hasDataInColumn)، و[cellVisible] بيخفي قيمة خانة
/// معينة ويعرض "-" (خصوصية الردود المعلقة).
class ReplyUnitsTable extends StatelessWidget {
  const ReplyUnitsTable({
    super.key,
    required this.rows,
    required this.columns,
    this.leading = const [],
    this.trailing = const [],
    this.selectedIds,
    this.onToggle,
    this.allSelected = false,
    this.onToggleAll,
    this.cellVisible,
    this.zeroDefaultPriceKeys = const {},
    this.showDetailsColumn = true,
    this.translateAccessories = false,
    this.headerLabels = const {},
  });

  /// عناوين أعمدة مخصوصة للجدول ده (مفتاح الحقل => مفتاح الترجمة)
  final Map<String, String> headerLabels;

  /// كماليات أخرى بتتترجم من ملف الترجمة (جدول التوصيات)
  final bool translateAccessories;

  /// آخر عمود (زرار تفاصيل الوحدة). متشال من جدول التوصيات.
  final bool showDetailsColumn;

  /// الأعمدة اللي لو قيمتها فاضية أو 0 بتتعرض "0 جنيه مصري" بدل "-"
  final Set<String> zeroDefaultPriceKeys;

  final List<ReplyUnitRow> rows;
  final List<String> columns;
  final List<ReplyExtraColumn> leading;
  final List<ReplyExtraColumn> trailing;

  /// لو null الجدول من غير checkboxes
  final Set<int>? selectedIds;
  final void Function(int unitId, bool selected)? onToggle;
  final bool allSelected;
  final ValueChanged<bool>? onToggleAll;
  final bool Function(Map<String, dynamic> unit, String key)? cellVisible;

  static const double _cellWidth = 140;
  static const double _checkWidth = 48;
  static const double _detailsWidth = 64;
  static const _headerColor = Color(0xffEEF1FB);
  static const _borderColor = Color(0xffE4E6EF);

  bool get _selectable => selectedIds != null;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(context),
            for (var i = 0; i < rows.length; i++) _row(context, rows[i], i),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      color: _headerColor,
      child: Row(
        children: [
          if (_selectable)
            SizedBox(
              width: _checkWidth,
              child: Checkbox(
                activeColor: const Color(0xff202477),
                checkColor: Colors.white,
                side: const BorderSide(color: Color(0xff202477), width: 1.5),
                value: allSelected,
                onChanged: onToggleAll == null
                    ? null
                    : (v) => onToggleAll!(v ?? false),
              ),
            ),
          for (final c in leading) _headerCell(c.title, c.width),
          for (final key in columns)
            _headerCell(
              (headerLabels[key] ??
                      ReplyTableColumns.field(key)?.labelKey ??
                      key)
                  .tr(),
              _cellWidth,
            ),
          for (final c in trailing) _headerCell(c.title, c.width),
          if (showDetailsColumn) _headerCell(LangKeys.view.tr(), _detailsWidth),
        ],
      ),
    );
  }

  Widget _headerCell(String title, double width) => SizedBox(
    width: width,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xff202477),
        ),
      ),
    ),
  );

  Widget _row(BuildContext context, ReplyUnitRow row, int index) {
    final id = row.unitId;
    return Container(
      decoration: BoxDecoration(
        color: index.isEven ? Colors.white : const Color(0xffFAFBFF),
        border: const Border(top: BorderSide(color: _borderColor)),
      ),
      child: Row(
        children: [
          if (_selectable)
            SizedBox(
              width: _checkWidth,
              child: Checkbox(
                activeColor: const Color(0xff202477),
                checkColor: Colors.white,
                side: const BorderSide(color: Color(0xff202477), width: 1.5),
                value: id != null && selectedIds!.contains(id),
                onChanged: id == null || onToggle == null
                    ? null
                    : (v) => onToggle!(id, v ?? false),
              ),
            ),
          for (final c in leading)
            SizedBox(width: c.width, child: c.cell(context, row)),
          for (final key in columns)
            SizedBox(width: _cellWidth, child: _valueCell(context, row, key)),
          for (final c in trailing)
            SizedBox(width: c.width, child: c.cell(context, row)),
          if (showDetailsColumn)
            SizedBox(
              width: _detailsWidth,
              child: IconButton(
                tooltip: LangKeys.viewDetails.tr(),
                icon: const Icon(
                  Icons.visibility_outlined,
                  color: Color(0xff202477),
                  size: 20,
                ),
                onPressed: () => RecommendedUnitSheet.show(
                  context,
                  RecommendedData.fromJson(row.unit),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _valueCell(BuildContext context, ReplyUnitRow row, String key) {
    if (cellVisible != null && !cellVisible!(row.unit, key)) {
      return const ReplyTextCell('-');
    }
    final field = ReplyTableColumns.field(key);
    if (field == null) return const ReplyTextCell('-');

    if (field.kind == RecommendedFieldKind.image) {
      final url = RecommendedFields.display(context, row.unit, field);
      if (url == null) return const ReplyTextCell('-');
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: () => showUnitGalleryDialog(context, [url]),
          icon: const Icon(Icons.image_outlined, size: 18),
          // موقع الوحدة في المخطط الرئيسي: "عرض الموقع" وبيفتح الصورة
          label: Text(
            key == 'locationInMasterPlan'
                ? LangKeys.viewLocation.tr()
                : LangKeys.view.tr(),
          ),
        ),
      );
    }

    if (translateAccessories && key == 'otherAccessories') {
      return ReplyTextCell(_accessoriesText(row.unit) ?? '-');
    }

    final value = RecommendedFields.display(context, row.unit, field);
    // أعمدة أسعار معينة (التوصيات): فاضي أو null أو 0 => "0 جنيه مصري"
    if (value == null && zeroDefaultPriceKeys.contains(key)) {
      return ReplyTextCell(LangKeys.zeroEgyptianPounds.tr());
    }
    final text = value ?? '-';
    if (key == 'status')
      return _StatusBadge(raw: row.unit['status'], text: text);
    return ReplyTextCell(text);
  }
}

/// كماليات أخرى من ملف الترجمة: `land_share` => مفتاح "Land Share" =>
/// "حصة أرض". لو مفيش مفتاح بيتعرض الاسم زي ما هو.
String? _accessoriesText(Map<String, dynamic> unit) {
  final raw = ReplyUnitsLogic.fieldValue(unit, 'otherAccessories');
  final values = raw is Iterable ? raw : (raw == null ? const [] : [raw]);
  final labels = <String>{};
  for (final value in values) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty || text == 'null') continue;
    final titleKey = text
        .split(RegExp(r'[_\s]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
    String label = text;
    for (final k in [titleKey, text]) {
      final translated = k.tr();
      if (translated != k) {
        label = translated;
        break;
      }
    }
    labels.add(label);
  }
  return labels.isEmpty ? null : labels.join(LangKeys.listSeparator.tr());
}

/// خانة نص عادية في الجدول
class ReplyTextCell extends StatelessWidget {
  const ReplyTextCell(this.text, {super.key, this.bold = false});

  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    child: Text(
      text,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 12,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        color: const Color(0xff333333),
      ),
    ),
  );
}

/// حالة الوحدة: مباع / متاح / جديد / محجوز بألوان الويب
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.raw, required this.text});

  final dynamic raw;
  final String text;

  Color get _color {
    switch (raw?.toString()) {
      case 'sold':
        return const Color(0xffF1416C);
      case 'available':
        return const Color(0xff3E97FF);
      case 'new':
        return const Color(0xff50CD89);
      case 'reserved':
        return const Color(0xff7239EA);
      default:
        return const Color(0xff666666);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (text == '-') return const ReplyTextCell('-');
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
