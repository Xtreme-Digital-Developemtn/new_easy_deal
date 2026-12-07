import 'package:easy_deal/core/themes/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:easy_deal/lang/lang_keys.dart';

/// حالة «مفيش بيانات» — رسالة واحدة واضحة بلا أزرار.
class RepliesEmptyState extends StatelessWidget {
  const RepliesEmptyState({
    super.key,
    required this.messageKey,
    this.icon = Icons.inbox_outlined,
  });

  final String messageKey;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: AppColors.grayLight),
          const SizedBox(height: 10),
          Text(
            messageKey.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.grayDarker),
          ),
        ],
      ),
    );
  }
}

/// حالة الخطأ — **منفصلة** عن الفراغ، ومعاها زرار إعادة محاولة.
class RepliesErrorState extends StatelessWidget {
  const RepliesErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 44, color: AppColors.errorDark),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(LangKeys.retry.tr()),
          ),
        ],
      ),
    );
  }
}
