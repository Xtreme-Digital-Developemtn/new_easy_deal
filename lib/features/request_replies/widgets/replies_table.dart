import 'package:easy_deal/core/extensions/lang.dart';
import 'package:easy_deal/core/themes/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:easy_deal/lang/lang_keys.dart';

import '../logic/column_defs.dart';
import '../logic/reply_row.dart';
import '../logic/unit_display.dart';
import '../models/unit.dart';
import '../translations/enum_labels.dart';
import 'diagram_dialog.dart';
import 'status_chip.dart';

/// إعدادات عمود الـcheckbox. `null` معناها الجدول من غير تحديد.
class TableSelection {
  const TableSelection({
    required this.isSelected,
    required this.onToggle,
    required this.allSelected,
    required this.onToggleAll,
  });

  final bool Function(ReplyRow row) isSelected;
  final void Function(ReplyRow row) onToggle;

  /// كل **المرئي** محدد؟
  final bool allSelected;
  final VoidCallback onToggleAll;
}

/// عمود إجراءات في آخر الجدول (تواصل، إتمام الطلب، العمليات).
class TableActionColumn {
  const TableActionColumn({
    required this.labelKey,
    required this.builder,
    this.width = 120,
  });

  final String labelKey;
  final double width;
  final Widget Function(BuildContext context, ReplyRow row) builder;
}

/// جدول الردود: أفقي قابل للتمرير، وبيبني العنوان والصفوف من **نفس**
/// قائمة الأعمدة [columns].
///
/// ⚠️ ممنوع تمرّر أعمدة للعنوان مختلفة عن اللي الصفوف بتقرا منها —
/// ده اللي كان بيعمل عمود فاضي زائد وانزياح في الأعمدة.
class RepliesTable extends StatelessWidget {
  const RepliesTable({
    super.key,
    required this.columns,
    required this.rows,
    this.sortField,
    this.sortAscending = true,
    this.onSort,
    this.selection,
    this.actionColumns = const [],
    this.startIndex = 0,
  });

  final List<ColumnDef> columns;
  final List<ReplyRow> rows;
  final String? sortField;
  final bool sortAscending;
  final ValueChanged<String>? onSort;
  final TableSelection? selection;
  final List<TableActionColumn> actionColumns;

  /// رقم أول صف في الصفحة الحالية (للباجينيشن).
  final int startIndex;

  static const double _indexWidth = 44;
  static const double _checkboxWidth = 48;
  static const double _rowPadding = 12;

  double get _tableWidth {
    var width = _indexWidth + _rowPadding * 2 + 2;
    if (selection != null) width += _checkboxWidth;
    for (final column in columns) {
      width += column.width;
    }
    for (final column in actionColumns) {
      width += column.width;
    }
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final width = _tableWidth < MediaQuery.sizeOf(context).width - 32
        ? MediaQuery.sizeOf(context).width - 32
        : _tableWidth;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.grayLightest),
        ),
        child: Column(
          children: [
            _header(context),
            for (var i = 0; i < rows.length; i++)
              _row(context, rows[i], startIndex + i + 1),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final select = selection;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.gray1,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: _rowPadding,
        vertical: 10,
      ),
      child: Row(
        children: [
          if (select != null)
            SizedBox(
              width: _checkboxWidth,
              child: Checkbox(
                value: select.allSelected,
                onChanged: (_) => select.onToggleAll(),
              ),
            ),
          const SizedBox(width: _indexWidth, child: _HeaderText('#')),
          for (final column in columns)
            SizedBox(
              width: column.width,
              child: _SortableHeader(
                label: column.labelKey.tr(),
                sortable: column.sortable && onSort != null,
                active: sortField == column.field,
                ascending: sortAscending,
                onTap: () => onSort?.call(column.field),
              ),
            ),
          for (final column in actionColumns)
            SizedBox(
              width: column.width,
              child: _HeaderText(column.labelKey.tr()),
            ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, ReplyRow row, int number) {
    final select = selection;
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.backgroundLight)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: _rowPadding,
        vertical: 10,
      ),
      child: Row(
        children: [
          if (select != null)
            SizedBox(
              width: _checkboxWidth,
              child: Checkbox(
                value: select.isSelected(row),
                onChanged: (_) => select.onToggle(row),
              ),
            ),
          SizedBox(
            width: _indexWidth,
            child: Text(
              '$number',
              style: const TextStyle(fontSize: 12, color: AppColors.grayDarker),
            ),
          ),
          // الخلايا بتتبنى من نفس [columns] اللي العنوان اتبنى منها،
          // فالعدد متساوي دايمًا.
          for (final column in columns)
            SizedBox(
              width: column.width,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: _cell(context, column, row),
              ),
            ),
          for (final column in actionColumns)
            SizedBox(width: column.width, child: column.builder(context, row)),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, ColumnDef column, ReplyRow row) {
    final value = row.valueOf(column);
    final unit = row.unit;

    switch (column.kind) {
      case CellKind.status:
        return StatusChip(
          status: value == kHiddenValue
              ? null
              : unit.resolveField('status')?.toString(),
        );

      case CellKind.finishing:
        return FinishingChip(
          finishingType: value == kHiddenValue
              ? null
              : unit.resolveField('finishingType')?.toString(),
        );

      case CellKind.price:
        final perMeter = column.field == 'pricePerMeterInCash';
        return PriceCell(
          cash: _resolvedNum(
            unit,
            perMeter ? 'pricePerMeterInCash' : 'totalPriceInCash',
          ),
          installment: _resolvedNum(
            unit,
            perMeter ? 'pricePerMeterInInstallment' : 'totalPriceInInstallment',
          ),
          cashLabel: LangKeys.cash.tr(),
          installmentLabel: LangKeys.installment.tr(),
        );

      case CellKind.floor:
        // الشرط والقيمة من نفس المسار: الدور المترجم ورقمه جنب بعض.
        final floorRaw = unit.resolveField('floor')?.toString();
        final floorLabel = floorRaw == null
            ? null
            : EnumLabels.label(floorRaw, context.isArabic);
        final floorNumber = unit.resolveField('floorNumber')?.toString();
        final parts = [
          floorLabel,
          floorNumber,
        ].where((part) => part != null && part.trim().isNotEmpty).join(' ');
        return _PlainText(parts.isEmpty ? kHiddenValue : parts);

      case CellKind.diagram:
        // الخلية قابلة للضغط دايمًا: من غير صورة الـdialog بيعرض
        // الرسالة البديلة بدل ما يفتح فاضي.
        return InkWell(
          onTap: () =>
              DiagramDialog.show(context, value == kHiddenValue ? null : value),
          child: Row(
            children: [
              const Icon(
                Icons.map_outlined,
                size: 16,
                color: AppColors.primaryDark,
              ),
              const SizedBox(width: 4),
              Text(
                LangKeys.viewAction.tr(),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );

      case CellKind.text:
        // الحقول اللي قيمها enum بتتترجم، والقيمة غير المعروفة بتتعرض
        // زي ما هي مش فراغ.
        if (_enumFields.contains(column.field) && value != kHiddenValue) {
          return _PlainText(EnumLabels.label(value, context.isArabic));
        }
        return _PlainText(value);
    }
  }

  /// قيمة رقمية محلولة (جذر أو `additionalDetails`)، أو `null`.
  /// الفحص بـ`!= null` عند الاستخدام — القيمة `0` صحيحة.
  static num? _resolvedNum(Unit unit, String field) {
    final raw = unit.resolveField(field);
    if (raw is num) return raw;
    return num.tryParse('${raw ?? ''}');
  }

  static const Set<String> _enumFields = {
    'unitOperation',
    'type',
    'subUnitType',
    'deliveryStatus',
    'view',
    'compoundType',
    'paymentSystem',
  };
}

class _PlainText extends StatelessWidget {
  const _PlainText(this.value);

  final String value;

  @override
  Widget build(BuildContext context) => Text(
    value,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
  );
}

class _HeaderText extends StatelessWidget {
  const _HeaderText(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: AppColors.textDark,
    ),
  );
}

class _SortableHeader extends StatelessWidget {
  const _SortableHeader({
    required this.label,
    required this.sortable,
    required this.active,
    required this.ascending,
    required this.onTap,
  });

  final String label;
  final bool sortable;
  final bool active;
  final bool ascending;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (!sortable) return _HeaderText(label);
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Flexible(child: _HeaderText(label)),
          if (active)
            Icon(
              ascending ? Icons.arrow_upward : Icons.arrow_downward,
              size: 13,
              color: AppColors.primaryDark,
            ),
        ],
      ),
    );
  }
}

/// باجينيشن أسفل الجدول.
class RepliesPagination extends StatelessWidget {
  const RepliesPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onChanged,
  });

  final int page;
  final int pageCount;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    if (pageCount <= 1) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: page > 0 ? () => onChanged(page - 1) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Text(
            LangKeys.pageIndicator.tr(
              namedArgs: {'current': '${page + 1}', 'total': '$pageCount'},
            ),
            style: const TextStyle(fontSize: 13),
          ),
          IconButton(
            onPressed: page < pageCount - 1 ? () => onChanged(page + 1) : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
