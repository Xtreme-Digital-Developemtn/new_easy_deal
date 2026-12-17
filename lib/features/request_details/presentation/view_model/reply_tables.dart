import '../../../../core/utils/app_consts/session_cache.dart';
import '../../../../main_imports.dart';
import '../../data/config/reply_table_columns.dart';
import '../../data/config/reply_units_logic.dart';
import '../../data/models/replies_model.dart';
import 'request_details_states.dart';
import 'request_details_types.dart';
import 'request_unit_lists.dart';

/// جداول الردود / المعلقة / التوصيات: الصفوف والأعمدة والاختيار.
/// من غير فلاتر: كل الوحدات في جدول واحد.
mixin ReplyTables on RequestUnitLists {
  final Set<int> selectedReplyUnitIds = {};
  final Set<int> selectedRecommendedUnitIds = {};

  // ================= الصفوف =================
  /// صفوف "الردود": كل وحدات كل الردود
  List<ReplyUnitRow> get replyRows => [
    for (final reply in repliesList)
      for (final unit in reply.units ?? const <Units>[])
        if (unit.raw != null)
          ReplyUnitRow(unit: unit.raw!, unitId: unit.id, reply: reply),
  ];

  List<ReplyUnitRow> get pendingRows => [
    for (final item in sentResponsesList)
      if (item.raw != null) ReplyUnitRow(unit: item.raw!, unitId: item.id),
  ];

  List<ReplyUnitRow> get recommendedRows => [
    for (final item in recommendedList)
      if (item.raw != null) ReplyUnitRow(unit: item.raw!, unitId: item.id),
  ];

  // ================= الأعمدة =================
  List<String> get replyColumns =>
      _columnsFor(ReplyTableKind.replies, replyRows);

  List<String> get pendingColumns =>
      _columnsFor(ReplyTableKind.pendingReplies, pendingRows);

  List<String> get recommendedColumns =>
      _columnsFor(ReplyTableKind.recommendations, recommendedRows);

  /// الأعمدة بتتحسب من كل الوحدات اللي اتحملت (زي الويب) ومع شروط الدور
  List<String> _columnsFor(ReplyTableKind table, List<ReplyUnitRow> rows) {
    final units = [for (final row in rows) row.unit];
    final isRecommended = table == ReplyTableKind.recommendations;

    bool isVisible(String key) =>
        // أعمدة أسعار التوصيات التلاتة بتظهر دايماً حتى لو كلها فاضية
        // ("0 جنيه مصري")
        (isRecommended &&
            ReplyTableColumns.zeroDefaultPriceKeys.contains(key)) ||
        // الصفر في التوصيات بيتحسب فاضي زي الويب
        ReplyUnitsLogic.hasDataInColumn(units, key, zeroIsEmpty: isRecommended);

    return ReplyTableColumns.keysFor(
      table,
      userRole: SessionCache.role,
    ).where(isVisible).toList();
  }

  /// زرار "رد" تحت جدول الردود: المستخدم مش صاحب الطلب
  bool get showReplyButtonInReplies => !isOwner;

  /// عمود "الخيارات": المستخدم مش client
  bool get showOperationsColumn => !isClient;

  // ================= خصوصية الردود المعلقة =================
  PendingSender pendingSenderFor(Map<String, dynamic> unit) =>
      ReplyUnitsLogic.pendingSender(
        unit,
        userId: SessionCache.userId,
        requestId: requestDetailsModel?.data?.id,
        currentUserName: CacheHelper.getData(
          key: StorageKeys.userName,
        )?.toString(),
        currentUserPhone: CacheHelper.getData(
          key: StorageKeys.userPhone,
        )?.toString(),
      );

  /// الخانات الخاصة في المعلقة (العنوان ورقم العقار والمشروع...) بتظهر "-"
  /// إلا لو الوحدة بتاعة الوسيط أو وحدة مطور هو اللي بعتها
  bool canSeePendingCell(Map<String, dynamic> unit, String key) =>
      ReplyUnitsLogic.canSeePendingCell(
        unit,
        key,
        userId: SessionCache.userId,
        requestId: requestDetailsModel?.data?.id,
      );

  // ================= الاختيار =================
  Set<int> selectedIdsOf(ReplyTableKind table) =>
      table == ReplyTableKind.recommendations
      ? selectedRecommendedUnitIds
      : selectedReplyUnitIds;

  List<ReplyUnitRow> _selectableRowsOf(ReplyTableKind table) =>
      table == ReplyTableKind.recommendations ? recommendedRows : replyRows;

  Set<int> _rowIdsOf(ReplyTableKind table) =>
      _selectableRowsOf(table).map((row) => row.unitId).whereType<int>().toSet();

  /// المختار والموجود فعلاً في الجدول. الوحدة اللي اختفت بعد الأرشفة أو
  /// الريفرش ممكن يفضل الـ id بتاعها متخزن، فالرد بيتبعت من هنا.
  Set<int> visibleSelectedIdsOf(ReplyTableKind table) =>
      selectedIdsOf(table).intersection(_rowIdsOf(table));

  void toggleUnitSelection(ReplyTableKind table, int unitId, bool selected) {
    final ids = selectedIdsOf(table);
    selected ? ids.add(unitId) : ids.remove(unitId);
    emit(ReplyUnitsChangedState());
  }

  /// "اختيار الكل" بيختار كل وحدات الجدول
  void toggleAllUnits(ReplyTableKind table, bool selected) {
    final ids = selectedIdsOf(table)..clear();
    if (selected) {
      ids.addAll(_rowIdsOf(table));
    }
    emit(ReplyUnitsChangedState());
  }

  bool isAllSelected(ReplyTableKind table) {
    final rowIds = _rowIdsOf(table);
    return rowIds.isNotEmpty && selectedIdsOf(table).containsAll(rowIds);
  }
}
