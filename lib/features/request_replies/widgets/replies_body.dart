import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:easy_deal/lang/lang_keys.dart';

import '../logic/filters.dart';
import '../view_model/replies_state.dart';
import 'compound_filter.dart';
import 'empty_state.dart';
import 'source_filter.dart';

/// الهيكل المشترك للشاشتين: الفلاتر + **أربع حالات منفصلة**
/// (تحميل / خطأ / فراغ كلي / فراغ للفلتر) + الجدول.
///
/// ⚠️ الخطأ مش فراغ: لازم يبان كخطأ مع زرار إعادة محاولة، مش «لا توجد ردود».
class RepliesBody extends StatelessWidget {
  const RepliesBody({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onSourceChanged,
    required this.onCompoundChanged,
    required this.tableBuilder,
    this.bottom,
  });

  final RepliesState state;
  final VoidCallback onRetry;
  final ValueChanged<UnitSource> onSourceChanged;
  final ValueChanged<CompoundScope> onCompoundChanged;

  /// الجدول + الباجينيشن — بيتبنى في حالة وجود بيانات بس.
  final WidgetBuilder tableBuilder;

  /// زراير أسفل الشاشة (زرار «الرد» مثلاً).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final failure = state.failure;
    if (failure != null) {
      return RepliesErrorState(
        message:
            failure.serverMessage ??
            failure.messageKey.tr(namedArgs: failure.args),
        onRetry: onRetry,
      );
    }

    if (state.totalUnits == 0) {
      return const RepliesEmptyState(messageKey: LangKeys.noRepliesYet);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _filters(),
        const SizedBox(height: 12),
        // الفلاتر بتفضل ظاهرة في حالة الفراغ للفلتر، عشان المستخدم
        // يقدر يرجع لمصدر فيه بيانات.
        if (state.visibleUnits.isEmpty)
          const RepliesEmptyState(
            messageKey: LangKeys.noRepliesForThisSource,
            icon: Icons.filter_alt_off_outlined,
          )
        else
          tableBuilder(context),
        if (bottom != null) bottom!,
      ],
    );
  }

  Widget _filters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SourceFilter(
          active: state.source,
          onChanged: onSourceChanged,
          // الأعداد الكلية، مش المفلترة.
          ownCount: countForSource(state.groups, UnitSource.own),
          developersCount: countForSource(state.groups, UnitSource.developers),
        ),
        const SizedBox(height: 8),
        CompoundFilter(
          active: state.compound,
          onChanged: onCompoundChanged,
          countFor: (scope) =>
              countForCompound(state.groups, state.source, scope),
        ),
      ],
    );
  }
}
