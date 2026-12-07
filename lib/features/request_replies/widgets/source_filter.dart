import 'package:easy_deal/core/themes/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:easy_deal/lang/lang_keys.dart';

import '../logic/filters.dart';

/// زرار فلترة واحد بنفس الشكل في كل الفلاتر.
class FilterChipButton extends StatelessWidget {
  const FilterChipButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryDark : AppColors.gray1,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primaryDark : AppColors.grayLightest,
          ),
        ),
        child: Text(
          count == null ? label : '$label ($count)',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// فلتر المصدر: وحدات المطورين / وحداتي.
///
/// ⚠️ الأعداد المعروضة هي **الكلية** مش المفلترة، عشان المستخدم يقدر
/// يرجع من فلتر فاضي.
class SourceFilter extends StatelessWidget {
  const SourceFilter({
    super.key,
    required this.active,
    required this.onChanged,
    required this.ownCount,
    required this.developersCount,
  });

  final UnitSource active;
  final ValueChanged<UnitSource> onChanged;
  final int ownCount;
  final int developersCount;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilterChipButton(
          label: LangKeys.unitSourceOwn.tr(),
          count: ownCount,
          selected: active == UnitSource.own,
          onTap: () => onChanged(UnitSource.own),
        ),
        FilterChipButton(
          label: LangKeys.unitSourceDevelopers.tr(),
          count: developersCount,
          selected: active == UnitSource.developers,
          onTap: () => onChanged(UnitSource.developers),
        ),
      ],
    );
  }
}
