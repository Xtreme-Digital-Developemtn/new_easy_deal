import 'package:easy_deal/core/extensions/lang.dart';
import 'package:easy_deal/core/shared_widgets/global_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:easy_deal/lang/lang_keys.dart';

import 'data/request_replies_repo.dart';
import 'logic/column_defs.dart';
import 'logic/reply_row.dart';
import 'models/current_user.dart';
import 'view_model/replies_cubit.dart';
import 'view_model/replies_state.dart';
import 'widgets/replies_body.dart';
import 'widgets/replies_table.dart';

/// شاشة «الردود المعلقة» — عرض فقط.
///
/// بتعرض كل البيانات بمنطق **الملكية**: الأعمدة موجودة دايمًا والمحتوى
/// بيتغير حسب دور المستخدم بالنسبة لكل وحدة (شوف `UnitDisplay`).
///
/// مفيش checkboxes ولا أزرار عمليات هنا.
class PendingRepliesScreen extends StatelessWidget {
  const PendingRepliesScreen({
    super.key,
    required this.repo,
    required this.requestId,
    required this.currentUser,
  });

  final RequestRepliesRepo repo;
  final int requestId;
  final CurrentUser currentUser;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RepliesCubit>(
      create: (_) => RepliesCubit(
        repo: repo,
        requestId: requestId,
        currentUser: currentUser,
      )..load(),
      child: const _PendingRepliesView(),
    );
  }
}

class _PendingRepliesView extends StatelessWidget {
  const _PendingRepliesView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GlobalAppBar(title: LangKeys.pendingRepliesTitle),
      body: BlocBuilder<RepliesCubit, RepliesState>(
        builder: (context, state) {
          final cubit = context.read<RepliesCubit>();
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: RepliesBody(
              state: state,
              onRetry: cubit.load,
              onSourceChanged: cubit.changeSource,
              onCompoundChanged: cubit.changeCompound,
              tableBuilder: (context) => _table(context, cubit, state),
            ),
          );
        },
      ),
    );
  }

  Widget _table(BuildContext context, RepliesCubit cubit, RepliesState state) {
    // الأعمدة الظاهرة بتتبنى **مرة واحدة** وتتستخدم للعنوان والصفوف.
    final columns = visibleColumnsOf(
      pendingRepliesColumns,
      role: cubit.currentUser.normalizedRole,
      // الفحص على الوحدات المرئية بعد الفلترة، لا على البيانات الخام.
      visibleUnits: state.visibleUnits,
    );

    final allRows = buildRows(
      state.visibleGroups,
      currentUser: cubit.currentUser,
      requestId: cubit.requestId,
      isArabic: context.isArabic,
    );

    final sortColumn = _columnOf(columns, state.sortField);
    final sorted = sortRows(
      allRows,
      sortColumn,
      ascending: state.sortAscending,
    );
    final pageRows = pageOfRows(sorted, state.page, state.pageSize);

    return Column(
      children: [
        RepliesTable(
          columns: columns,
          rows: pageRows,
          sortField: state.sortField,
          sortAscending: state.sortAscending,
          onSort: cubit.sortBy,
          startIndex: state.page * state.pageSize,
        ),
        RepliesPagination(
          page: state.page,
          pageCount: state.pageCount,
          onChanged: cubit.changePage,
        ),
      ],
    );
  }

  ColumnDef? _columnOf(List<ColumnDef> columns, String? field) {
    if (field == null) return null;
    for (final column in columns) {
      if (column.field == field) return column;
    }
    return null;
  }
}
