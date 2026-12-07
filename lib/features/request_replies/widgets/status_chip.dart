import 'package:easy_deal/core/extensions/lang.dart';
import 'package:easy_deal/core/themes/app_colors.dart';
import 'package:flutter/material.dart';

import '../translations/enum_labels.dart';

/// حالة الوحدة كـchip بلون. القيمة غير المعروفة بتتعرض **كنص خام**
/// بلون محايد، مش فراغ.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final String? status;

  static const Map<String, (Color, Color)> _palette = {
    'sold': (AppColors.errorDark, AppColors.errorVeryLight),
    'available': (AppColors.warningDark, AppColors.warningVeryLight),
    'new': (AppColors.successDark, AppColors.successVeryLight),
    'reserved': (AppColors.primaryDark, AppColors.primaryVeryLight),
  };

  @override
  Widget build(BuildContext context) {
    final raw = status?.trim();
    if (raw == null || raw.isEmpty) {
      return const Text('-', style: TextStyle(fontSize: 12));
    }

    // default للقيم غير المعروفة: نص خام بلون رمادي.
    final colors =
        _palette[raw.toLowerCase()] ?? (AppColors.grayDarkest, AppColors.gray1);

    return _ChipBox(
      label: EnumLabels.label(raw, context.isArabic),
      foreground: colors.$1,
      background: colors.$2,
    );
  }
}

class _ChipBox extends StatelessWidget {
  const _ChipBox({
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

/// chip نوع التشطيب. `on_brick` و`semi_finished` أحمر،
/// `company_finished` أخضر، والباقي أزرق — ومعاها default للقيم
/// غير المعروفة.
class FinishingChip extends StatelessWidget {
  const FinishingChip({super.key, required this.finishingType});

  final String? finishingType;

  @override
  Widget build(BuildContext context) {
    final raw = finishingType?.trim();
    if (raw == null || raw.isEmpty) {
      return const Text('-', style: TextStyle(fontSize: 12));
    }

    final (foreground, background) = switch (raw.toLowerCase()) {
      'on_brick' ||
      'semi_finished' => (AppColors.errorDark, AppColors.errorVeryLight),
      'company_finished' => (AppColors.successDark, AppColors.successVeryLight),
      _ => (AppColors.primaryDark, AppColors.primaryVeryLight),
    };

    return _ChipBox(
      label: EnumLabels.label(raw, context.isArabic),
      foreground: foreground,
      background: background,
    );
  }
}

/// السعر: كل قيمة في chip مستقل، فممكن يظهر الاتنين أو واحد.
///
/// ⚠️ الفحص بـ`!= null` لا truthy — السعر `0` سعر صحيح وكان بيختفي.
class PriceCell extends StatelessWidget {
  const PriceCell({
    super.key,
    required this.cash,
    required this.installment,
    required this.cashLabel,
    required this.installmentLabel,
  });

  final num? cash;
  final num? installment;
  final String cashLabel;
  final String installmentLabel;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      if (cash != null)
        _ChipBox(
          label: '$cashLabel: $cash',
          foreground: AppColors.primaryDark,
          background: AppColors.primaryVeryLight,
        ),
      if (installment != null)
        _ChipBox(
          label: '$installmentLabel: $installment',
          foreground: AppColors.orange,
          background: AppColors.warningVeryLight,
        ),
    ];

    if (chips.isEmpty) {
      return const Text('-', style: TextStyle(fontSize: 12));
    }

    return Wrap(spacing: 4, runSpacing: 4, children: chips);
  }
}
