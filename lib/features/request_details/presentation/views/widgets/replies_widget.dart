import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/utils/app_consts/session_cache.dart';
import '../../../../../core/utils/contact_launcher.dart';
import '../../../../../main_imports.dart';
import '../../../data/config/reply_table_columns.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';
import 'reply_units_filters.dart';
import 'reply_units_table.dart';

/// تاب "الردود" (request-replies في الويب): الوحدات اللي اتبعتت كرد على
/// الطلب، بفلتر المصدر والكمبوند، وأعمدة بتظهر حسب البيانات والدور.
class RepliesWidget extends StatefulWidget {
  const RepliesWidget({super.key});

  @override
  State<RepliesWidget> createState() => _RepliesWidgetState();
}

class _RepliesWidgetState extends State<RepliesWidget> {
  RequestDetailsCubit get _cubit => context.read<RequestDetailsCubit>();
  int? get _requestId => _cubit.requestDetailsModel?.data?.id;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_cubit.repliesList.isEmpty && _requestId != null) {
        _cubit.getReplies(requestId: _requestId!);
      }
    });
  }

  void _retry() {
    if (_requestId != null) _cubit.getReplies(requestId: _requestId!);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestDetailsCubit, RequestDetailsStates>(
      builder: (context, state) {
        final cubit = _cubit;

        if (state is GetRepliesLoadingState && cubit.repliesList.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Center(child: CustomLoading()),
          );
        }
        if (state is GetRepliesErrorState && cubit.repliesList.isEmpty) {
          return _ErrorRetry(message: state.error, onRetry: _retry);
        }
        if (!cubit.hasAnyReplies) {
          return ReplyUnitsNotice(
            title: LangKeys.noRepliesAvailable.tr(),
            message: LangKeys.noRepliesMessage.tr(),
          );
        }

        final rows = cubit.filteredReplyRows;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReplyUnitsFilters(
              source: cubit.repliesSource,
              compound: cubit.repliesCompound,
              onSourceChanged: (s) => cubit.setRepliesFilters(source: s),
              onCompoundChanged: (c) => cubit.setRepliesFilters(compound: c),
            ),
            if (rows.isEmpty)
              ReplyUnitsNotice(title: LangKeys.noRepliesForFilter.tr())
            else ...[
              ReplyUnitsTable(
                rows: rows,
                columns: cubit.replyColumns,
                selectedIds: cubit.selectedReplyUnitIds,
                allSelected: cubit.isAllSelected(ReplyTableKind.replies),
                onToggle: (id, v) =>
                    cubit.toggleUnitSelection(ReplyTableKind.replies, id, v),
                onToggleAll: (v) =>
                    cubit.toggleAllUnits(ReplyTableKind.replies, v),
                leading: [
                  ReplyExtraColumn(
                    title: LangKeys.brokerName.tr(),
                    cell: (_, row) =>
                        ReplyTextCell(row.reply?.brokerName ?? '-', bold: true),
                  ),
                ],
                trailing: [
                  ReplyExtraColumn(
                    title: LangKeys.replyColumnContact.tr(),
                    width: 110,
                    cell: (context, row) =>
                        _ContactCell(phone: row.reply?.brokerPhone),
                  ),
                  if (cubit.showDealColumn)
                    ReplyExtraColumn(
                      title: LangKeys.replyColumnFinishRequest.tr(),
                      cell: (context, row) => _DealCell(
                        onTap: () => cubit.finishDeal(
                            replyBrokerId: row.reply?.brokerId),
                      ),
                    ),
                  if (cubit.showOperationsColumn)
                    ReplyExtraColumn(
                      title: LangKeys.replyColumnOperations.tr(),
                      width: 90,
                      cell: (context, row) => _OperationsMenu(row: row),
                    ),
                ],
              ),
              if (cubit.repliesHasMore)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Center(
                    child: cubit.isLoadingMoreReplies
                        ? const CustomLoading()
                        : OutlinedButton(
                            onPressed: () => cubit.loadMoreReplies(
                                requestId: _requestId!),
                            child: Text(LangKeys.loadMore.tr()),
                          ),
                  ),
                ),
              if (cubit.showReplyButtonInReplies)
                ReplyActionButton(
                  disabled: cubit.isRepliedFromReplies,
                  loading: cubit.isSendingReply,
                  onPressed: () => cubit.sendReply(ReplyTableKind.replies),
                ),
            ],
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}

/// اتصال وواتساب للوسيط اللي بعت الرد. أيقونة المحادثة مش موجودة لأن شاشة
/// الشات في التطبيق مبتستقبلش مستخدم تفتح معاه.
class _ContactCell extends StatelessWidget {
  const _ContactCell({required this.phone});

  final String? phone;

  @override
  Widget build(BuildContext context) {
    if (!ContactLauncher.hasPhone(phone)) return const ReplyTextCell('-');
    return Row(
      children: [
        IconButton(
          tooltip: LangKeys.call.tr(),
          icon: const Icon(Icons.call, color: Color(0xff3E97FF), size: 20),
          onPressed: () => ContactLauncher.call(context, phone),
        ),
        IconButton(
          tooltip: LangKeys.whatsapp.tr(),
          icon: const Icon(Icons.chat, color: Color(0xff25D366), size: 20),
          onPressed: () => ContactLauncher.whatsApp(context, phone),
        ),
      ],
    );
  }
}

class _DealCell extends StatelessWidget {
  const _DealCell({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xff50CD89),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
          onPressed: onTap,
          child: Text(LangKeys.replyDealButton.tr(),
              style: const TextStyle(fontSize: 12)),
        ),
      );
}

enum _ReplyOperation { sendAsReply, makeRequest, archive }

class _OperationsMenu extends StatelessWidget {
  const _OperationsMenu({required this.row});

  final ReplyUnitRow row;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RequestDetailsCubit>();
    final unitId = row.unitId;
    final replyId = row.reply?.id;
    return PopupMenuButton<_ReplyOperation>(
      icon: const Icon(Icons.more_horiz, color: Color(0xff202477)),
      onSelected: (op) {
        switch (op) {
          case _ReplyOperation.sendAsReply:
            // نفس "إرسال كرد" في بيانات الوسيط: الوحدة تتبعت كرد على طلب تاني
            context.pushNamed(Routes.sendReplyView, arguments: {
              'unitIds': <int>[unitId!],
              'brokerId': SessionCache.brokerId ?? 0,
              'senderId': SessionCache.userId ?? 0,
            });
            break;
          case _ReplyOperation.makeRequest:
            cubit.makeRequestFromUnit(unitId!);
            break;
          case _ReplyOperation.archive:
            cubit.archiveReply(replyId!);
            break;
        }
      },
      itemBuilder: (_) => [
        if (unitId != null)
          PopupMenuItem(
            value: _ReplyOperation.sendAsReply,
            child: Text(LangKeys.replySendAsReply.tr()),
          ),
        if (unitId != null)
          PopupMenuItem(
            value: _ReplyOperation.makeRequest,
            child: Text(LangKeys.replyMakeRequest.tr()),
          ),
        if (replyId != null)
          PopupMenuItem(
            value: _ReplyOperation.archive,
            child: Text(LangKeys.replyArchive.tr()),
          ),
      ],
    );
  }
}

/// زرار "رد" تحت الجدول. بيتقفل بعد نجاح الرد.
class ReplyActionButton extends StatelessWidget {
  const ReplyActionButton({
    super.key,
    required this.disabled,
    required this.loading,
    required this.onPressed,
  });

  final bool disabled;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff202477),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            ),
            onPressed: disabled || loading ? null : onPressed,
            child: loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : Text(LangKeys.replyButton.tr()),
          ),
        ),
      );
}

class _ErrorRetry extends StatelessWidget {
  const _ErrorRetry({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: onRetry,
                child: Text(LangKeys.retry.tr()),
              ),
            ],
          ),
        ),
      );
}

/// نفس رسالة الخطأ + إعادة المحاولة للتابات التانية
class ReplyErrorRetry extends _ErrorRetry {
  const ReplyErrorRetry({required super.message, required super.onRetry});
}
