import '../models/current_user.dart';
import '../models/reply_group.dart';
import '../models/unit.dart';
import 'column_defs.dart';
import 'unit_display.dart';

/// صف واحد في الجدول: الوحدة + قيمها الجاهزة + مجموعة الوسيط بتاعتها.
///
/// [UnitDisplay] بتتحسب هنا مرة واحدة لكل وحدة، مش جوه الـ`build`.
class ReplyRow {
  const ReplyRow({
    required this.unit,
    required this.display,
    required this.group,
  });

  final Unit unit;
  final UnitDisplay display;
  final ReplyGroup group;

  int get unitId => unit.id;

  /// قيمة عمود معيّن في الصف ده.
  String valueOf(ColumnDef column) => column.value(unit, display, group);
}

/// بيفرّد المجموعات لصفوف، كل وحدة صف.
List<ReplyRow> buildRows(
  List<ReplyGroup> groups, {
  required CurrentUser currentUser,
  required int requestId,
  bool isArabic = true,
}) => groups
    .expand(
      (group) => group.units.map(
        (unit) => ReplyRow(
          unit: unit,
          display: UnitDisplay.from(
            unit,
            currentUser,
            requestId,
            isArabic: isArabic,
          ),
          group: group,
        ),
      ),
    )
    .toList(growable: false);

/// ترتيب الصفوف على عمود. القيم المحجوبة (`-`) دايمًا في الآخر.
List<ReplyRow> sortRows(
  List<ReplyRow> rows,
  ColumnDef? column, {
  bool ascending = true,
}) {
  if (column == null || !column.sortable) return rows;
  final sorted = List<ReplyRow>.from(rows);
  sorted.sort((a, b) {
    final result = compareCellValues(a.valueOf(column), b.valueOf(column));
    return ascending ? result : -result;
  });
  return sorted;
}

/// صفحة واحدة من الصفوف.
List<ReplyRow> pageOfRows(List<ReplyRow> rows, int page, int pageSize) {
  if (pageSize <= 0) return rows;
  final start = page * pageSize;
  if (start >= rows.length) return const [];
  final end = (start + pageSize).clamp(0, rows.length);
  return rows.sublist(start, end);
}
