import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../data/config/reply_units_logic.dart';

/// فلترين فوق جداول الردود والمعلقة والتوصيات: المصدر (المطورين / بياناتي)
/// والكمبوند (الكل / داخل / خارج). الويدجت للعرض بس، والفلترة في الكيوبت.
class ReplyUnitsFilters extends StatelessWidget {
  const ReplyUnitsFilters({
    super.key,
    required this.source,
    required this.compound,
    required this.onSourceChanged,
    required this.onCompoundChanged,
  });

  final UnitSourceFilter source;
  final CompoundFilter compound;
  final ValueChanged<UnitSourceFilter> onSourceChanged;
  final ValueChanged<CompoundFilter> onCompoundChanged;

  static String _sourceLabel(UnitSourceFilter s) => s == UnitSourceFilter.developers
      ? LangKeys.replyFilterFromDevelopers.tr()
      : LangKeys.replyFilterFromOwn.tr();

  static String _compoundLabel(CompoundFilter c) {
    switch (c) {
      case CompoundFilter.all:
        return LangKeys.compoundFilterAll.tr();
      case CompoundFilter.insideCompound:
        return LangKeys.compoundFilterInside.tr();
      case CompoundFilter.outsideCompound:
        return LangKeys.compoundFilterOutside.tr();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in UnitSourceFilter.values)
              _FilterChip(
                label: _sourceLabel(s),
                selected: s == source,
                onTap: () => onSourceChanged(s),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in CompoundFilter.values)
              _FilterChip(
                label: _compoundLabel(c),
                selected: c == compound,
                onTap: () => onCompoundChanged(c),
              ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: selected ? null : onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xff202477) : const Color(0xffEEF1FB),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : const Color(0xff202477),
          ),
        ),
      ),
    );
  }
}

/// رسالة حالة (فاضي / مفيش نتائج / الطلب منتهي) بنفس شكل تنبيهات الويب
class ReplyUnitsNotice extends StatelessWidget {
  const ReplyUnitsNotice({
    super.key,
    required this.title,
    this.message,
    this.success = false,
  });

  final String title;
  final String? message;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final color = success ? const Color(0xff159447) : const Color(0xff202477);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            success ? Icons.check_circle : Icons.error_outline,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.w700, color: color),
                ),
                if (message != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    message!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xff666666),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
