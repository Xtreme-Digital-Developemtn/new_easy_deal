import 'package:easy_deal/core/extensions/lang.dart';
import 'package:easy_deal/core/shared_widgets/global_app_bar.dart';
import 'package:easy_deal/core/themes/app_colors.dart';
import 'package:easy_deal/core/utils/contact_launcher.dart';
import 'package:easy_localization/easy_localization.dart';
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

/// شاشة «ردود الطلب» — تفاعلية.
///
/// الحجب هنا **بالصلاحية** لا بالملكية: قرار واحد لكل الجدول. مفيش عمود
/// لاسم المالك ورقمه، ولا لرقم المبنى والوحدة، ولا للعنوان التفصيلي.
/// ورقم الوسيط بيظهر جوه أزرار التواصل بس، مش كنص.
class RequestRepliesScreen extends StatelessWidget {
  const RequestRepliesScreen({
    super.key,
    required this.repo,
    required this.requestId,
    required this.currentUser,
    this.onOpenChat,
    this.onSendUnitAsReply,
    this.onCreateRequestFromUnit,
    this.onShowRatingDialog,
  });

  final RequestRepliesRepo repo;
  final int requestId;
  final CurrentUser currentUser;

  /// فتح المحادثة بالـ`userId` بتاع الوسيط (من المجموعة).
  final void Function(int userId)? onOpenChat;

  final void Function(ReplyRow row)? onSendUnitAsReply;
  final void Function(ReplyRow row)? onCreateRequestFromUnit;

  /// dialog التقييم بعد إتمام الطلب.
  final void Function(BuildContext context)? onShowRatingDialog;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RepliesCubit>(
      create: (_) => RepliesCubit(
        repo: repo,
        requestId: requestId,
        currentUser: currentUser,
      )..load(),
      child: _RequestRepliesView(
        onOpenChat: onOpenChat,
        onSendUnitAsReply: onSendUnitAsReply,
        onCreateRequestFromUnit: onCreateRequestFromUnit,
        onShowRatingDialog: onShowRatingDialog,
      ),
    );
  }
}

class _RequestRepliesView extends StatelessWidget {
  const _RequestRepliesView({
    this.onOpenChat,
    this.onSendUnitAsReply,
    this.onCreateRequestFromUnit,
    this.onShowRatingDialog,
  });

  final void Function(int userId)? onOpenChat;
  final void Function(ReplyRow row)? onSendUnitAsReply;
  final void Function(ReplyRow row)? onCreateRequestFromUnit;
  final void Function(BuildContext context)? onShowRatingDialog;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GlobalAppBar(title: LangKeys.requestRepliesTitle),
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
              bottom: _replyButton(context, cubit, state),
            ),
          );
        },
      ),
    );
  }

  Widget _table(BuildContext context, RepliesCubit cubit, RepliesState state) {
    final role = cubit.currentUser.normalizedRole;

    final columns = visibleColumnsOf(
      requestRepliesColumns,
      role: role,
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
          selection: TableSelection(
            isSelected: (row) => cubit.isSelected(row.unit),
            onToggle: (row) => cubit.toggleUnit(row.unitId),
            allSelected: cubit.areAllVisibleSelected,
            onToggleAll: cubit.toggleSelectAll,
          ),
          actionColumns: [
            TableActionColumn(
              labelKey: LangKeys.colContact,
              width: 130,
              builder: (context, row) => _contactButtons(context, row),
            ),
            // بيظهر للعميل بس ولحد ما الاتفاق يتم — وحالة الاتفاق جاية
            // من السيرفر، فمش بترجع بعد الـrefresh.
            if (cubit.canCompleteDeal)
              TableActionColumn(
                labelKey: LangKeys.completeRequestAction,
                width: 130,
                builder: (context, row) =>
                    _completeDealButton(context, cubit, state),
              ),
            // كل الأدوار ما عدا العميل.
            if (Roles.anyoneButClient(role))
              TableActionColumn(
                labelKey: LangKeys.colOperations,
                width: 70,
                builder: (context, row) => _operationsMenu(context, cubit, row),
              ),
          ],
        ),
        if (state.selectedUnitIds.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              LangKeys.selectedUnitsCount.tr(
                namedArgs: {'count': '${state.selectedUnitIds.length}'},
              ),
              style: const TextStyle(fontSize: 12, color: AppColors.grayDarker),
            ),
          ),
        RepliesPagination(
          page: state.page,
          pageCount: state.pageCount,
          onChanged: cubit.changePage,
        ),
      ],
    );
  }

  /// كل زرار بيظهر بس لو بياناته موجودة — مش بنبني روابط ناقصة.
  Widget _contactButtons(BuildContext context, ReplyRow row) {
    final phone = row.group.brokerPhone;
    final userId = row.group.userId;
    final hasPhone = ContactLauncher.hasPhone(phone);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (userId != null && onOpenChat != null)
          IconButton(
            tooltip: LangKeys.openChat.tr(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 34, height: 34),
            onPressed: () => onOpenChat!(userId),
            icon: const Icon(
              Icons.chat_bubble_outline,
              size: 17,
              color: AppColors.primaryDark,
            ),
          ),
        if (hasPhone)
          IconButton(
            tooltip: LangKeys.call.tr(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 34, height: 34),
            onPressed: () => ContactLauncher.call(context, phone),
            icon: const Icon(
              Icons.phone_outlined,
              size: 17,
              color: AppColors.primaryDark,
            ),
          ),
        if (hasPhone)
          IconButton(
            tooltip: LangKeys.whatsapp.tr(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 34, height: 34),
            onPressed: () => ContactLauncher.whatsApp(context, phone),
            icon: const Icon(
              Icons.forum_outlined,
              size: 17,
              color: AppColors.successDark,
            ),
          ),
        if (!hasPhone && (userId == null || onOpenChat == null))
          const Text('-', style: TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _completeDealButton(
    BuildContext context,
    RepliesCubit cubit,
    RepliesState state,
  ) {
    return TextButton(
      onPressed: state.isSubmitting
          ? null
          : () async {
              final done = await cubit.completeDeal();
              if (!context.mounted || !done) return;
              if (onShowRatingDialog != null) {
                onShowRatingDialog!(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(LangKeys.dealCompletedSuccessfully.tr()),
                  ),
                );
              }
            },
      child: Text(
        LangKeys.completeRequestAction.tr(),
        style: const TextStyle(fontSize: 12),
      ),
    );
  }

  Widget _operationsMenu(
    BuildContext context,
    RepliesCubit cubit,
    ReplyRow row,
  ) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      icon: const Icon(Icons.more_vert, size: 18),
      onSelected: (value) {
        switch (value) {
          case 'send':
            onSendUnitAsReply?.call(row);
          case 'create':
            onCreateRequestFromUnit?.call(row);
          case 'archive':
            cubit.archiveReply(row.unit);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(value: 'send', child: Text(LangKeys.sendAsReply.tr())),
        PopupMenuItem(
          value: 'create',
          child: Text(LangKeys.createRequestFromUnit.tr()),
        ),
        PopupMenuItem(
          value: 'archive',
          child: Text(LangKeys.archiveReply.tr()),
        ),
      ],
    );
  }

  /// زرار «الرد».
  ///
  /// بيظهر بس لما بيانات الطلب توصل ويتأكد إن المستخدم مش صاحب الطلب،
  /// وبيتعطّل **فعليًا** (`onPressed: null`) بعد نجاح الإرسال.
  Widget? _replyButton(
    BuildContext context,
    RepliesCubit cubit,
    RepliesState state,
  ) {
    if (!cubit.canReply) return null;

    final canSend =
        !state.replySent &&
        !state.isSubmitting &&
        state.selectedUnitIds.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: canSend
              ? () async {
                  final sent = await cubit.sendReply();
                  if (!context.mounted || !sent) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(LangKeys.replySentSuccessfully.tr()),
                    ),
                  );
                }
              : null,
          child: state.isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(LangKeys.replyAction.tr()),
        ),
      ),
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
