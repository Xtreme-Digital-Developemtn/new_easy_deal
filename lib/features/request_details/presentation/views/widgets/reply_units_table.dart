import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/shared_widgets/unit_gallery_dialog.dart';
import '../../../../../main_imports.dart';
import '../../../data/config/accessories_text.dart';
import '../../../data/config/recommended_fields.dart';
import '../../../data/config/reply_table_columns.dart';
import '../../../data/models/recommended_model.dart';
import '../../config/request_details_style.dart';
import '../../view_model/request_details_cubit.dart';
import 'recommended_unit_sheet.dart';
import 'reply_table_cells.dart';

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
///
/// كل قيمة بتتعرض في مربع بخلفية ملونة، وكل عمود بلون.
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
    this.showDetailsColumn = false,
    this.expandableTextKeys = const {},
  });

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

  /// الأعمدة اللي لو قيمتها فاضية أو 0 بتتعرض "0 جنيه مصري" بدل "-"
  final Set<String> zeroDefaultPriceKeys;

  /// آخر عمود: زرار بيفتح تفاصيل الوحدة ([RecommendedUnitSheet]). مقفول في
  /// كل الجداول حالياً.
  final bool showDetailsColumn;

  /// أعمدة نصها ممكن يبقى طويل (زي الملاحظات): الضغط على الخانة بيفتح
  /// ديالوج فيه الكلام كله بدل ما يفضل مقصوص
  final Set<String> expandableTextKeys;

  static const double _cellWidth = 140;
  static const double _checkWidth = 48;
  static const double _detailsWidth = 64;
  static const _headerColor = Color(0xffEEF1FB);
  static const _alternateRowColor = Color(0xffFAFBFF);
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
            _buildHeader(),
            for (final (i, row) in rows.indexed) _buildRow(context, row, i),
          ],
        ),
      ),
    );
  }

  // ================= صف العناوين =================
  Widget _buildHeader() {
    return Container(
      color: _headerColor,
      child: Row(
        children: [
          if (_selectable)
            _buildCheckbox(value: allSelected, onChanged: onToggleAll),
          for (final c in leading) _buildHeaderCell(c.title, c.width),
          for (final key in columns)
            _buildHeaderCell(
              ReplyTableColumns.headerLabelKey(key).tr(),
              _cellWidth,
            ),
          for (final c in trailing) _buildHeaderCell(c.title, c.width),
          if (showDetailsColumn)
            _buildHeaderCell(LangKeys.view.tr(), _detailsWidth),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String title, double width) => SizedBox(
    width: width,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: RequestDetailsColors.navy,
        ),
      ),
    ),
  );

  Widget _buildCheckbox({
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) => SizedBox(
    width: _checkWidth,
    child: Checkbox(
      activeColor: RequestDetailsColors.navy,
      checkColor: Colors.white,
      side: const BorderSide(color: RequestDetailsColors.navy, width: 1.5),
      value: value,
      onChanged: onChanged == null ? null : (v) => onChanged(v ?? false),
    ),
  );

  // ================= صفوف الوحدات =================
  Widget _buildRow(BuildContext context, ReplyUnitRow row, int index) {
    final id = row.unitId;
    final toggle = onToggle;
    return Container(
      decoration: BoxDecoration(
        color: index.isEven ? Colors.white : _alternateRowColor,
        border: const Border(top: BorderSide(color: _borderColor)),
      ),
      child: Row(
        children: [
          if (_selectable)
            _buildCheckbox(
              value: id != null && selectedIds!.contains(id),
              onChanged: id == null || toggle == null
                  ? null
                  : (selected) => toggle(id, selected),
            ),
          for (final c in leading)
            SizedBox(width: c.width, child: c.cell(context, row)),
          for (final (i, key) in columns.indexed)
            SizedBox(
              width: _cellWidth,
              // الأعمدة الإضافية في [leading] واخدة أول الألوان، فأعمدة
              // البيانات بتكمل بعدها
              child: _buildValueCell(context, row, key, leading.length + i),
            ),
          for (final c in trailing)
            SizedBox(width: c.width, child: c.cell(context, row)),
          if (showDetailsColumn)
            SizedBox(
              width: _detailsWidth,
              child: IconButton(
                tooltip: LangKeys.viewDetails.tr(),
                icon: const Icon(
                  Icons.visibility_outlined,
                  color: RequestDetailsColors.navy,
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

  Widget _buildValueCell(
    BuildContext context,
    ReplyUnitRow row,
    String key,
    int columnIndex,
  ) {
    final unit = row.unit;
    final field = ReplyTableColumns.field(key);
    final isHidden = cellVisible != null && !cellVisible!(unit, key);
    if (isHidden || field == null) return const ReplyTextCell.empty();

    if (key == 'otherAccessories') {
      return ReplyChipCell(
        accessoriesText(unit) ?? emptyCellText,
        columnIndex: columnIndex,
      );
    }

    final value = RecommendedFields.display(context, unit, field);

    if (value == null) {
      // أعمدة أسعار معينة (التوصيات): فاضي أو null أو 0 => "0 جنيه مصري"
      return zeroDefaultPriceKeys.contains(key)
          ? ReplyChipCell(
              LangKeys.zeroEgyptianPounds.tr(),
              columnIndex: columnIndex,
            )
          : const ReplyTextCell.empty();
    }

    if (field.kind == RecommendedFieldKind.image) {
      return ReplyChipCell(
        // موقع الوحدة في المخطط الرئيسي: "عرض الموقع" وبيفتح الصورة
        (key == 'locationInMasterPlan' ? LangKeys.viewLocation : LangKeys.view)
            .tr(),
        columnIndex: columnIndex,
        icon: Icons.image_outlined,
        onTap: () => showUnitGalleryDialog(context, [value]),
      );
    }
    if (key == 'status') {
      return UnitStatusCell(status: unit['status'], text: value);
    }
    if (expandableTextKeys.contains(key)) {
      return ReplyChipCell(
        value,
        columnIndex: columnIndex,
        icon: Icons.open_in_full,
        onTap: () => _showFullText(
          context,
          ReplyTableColumns.headerLabelKey(key).tr(),
          value,
        ),
      );
    }
    return ReplyChipCell(value, columnIndex: columnIndex);
  }

  static void _showFullText(BuildContext context, String title, String text) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: RequestDetailsColors.navy,
          ),
        ),
        content: SingleChildScrollView(
          child: SelectableText(
            text,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: RequestDetailsColors.bodyText,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(LangKeys.closeAction.tr()),
          ),
        ],
      ),
    );
  }
}
