import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:easy_deal/lang/lang_keys.dart';

import '../logic/filters.dart';
import 'source_filter.dart';

/// فلتر نطاق الكمبوند — بأربعة أزرار، و`village` واحدة منها لأنها
/// موجودة فعلًا في البيانات.
class CompoundFilter extends StatelessWidget {
  const CompoundFilter({
    super.key,
    required this.active,
    required this.onChanged,
    required this.countFor,
  });

  final CompoundScope active;
  final ValueChanged<CompoundScope> onChanged;

  /// العدد الكلي في النطاق ده (قبل فلتر الكمبوند الحالي).
  final int Function(CompoundScope scope) countFor;

  static String labelKeyOf(CompoundScope scope) => switch (scope) {
    CompoundScope.all => LangKeys.compoundScopeAll,
    CompoundScope.insideCompound => LangKeys.insideCompound,
    CompoundScope.outsideCompound => LangKeys.outsideCompound,
    CompoundScope.village => LangKeys.village,
  };

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final scope in CompoundScope.values)
          FilterChipButton(
            label: labelKeyOf(scope).tr(),
            count: countFor(scope),
            selected: active == scope,
            onTap: () => onChanged(scope),
          ),
      ],
    );
  }
}
