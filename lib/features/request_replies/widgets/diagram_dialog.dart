import 'package:easy_deal/core/shared_widgets/custom_cached_network_image.dart';
import 'package:easy_deal/core/themes/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:easy_deal/lang/lang_keys.dart';

/// dialog المخطط. لو مفيش صورة بيعرض رسالة بديلة بدل ما يفتح فاضي.
class DiagramDialog extends StatelessWidget {
  const DiagramDialog({super.key, required this.imageUrl});

  final String? imageUrl;

  static Future<void> show(BuildContext context, String? imageUrl) =>
      showDialog<void>(
        context: context,
        builder: (_) => DiagramDialog(imageUrl: imageUrl),
      );

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    final hasImage = url != null && url.isNotEmpty && url != '-';

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    LangKeys.diagram.tr(),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (hasImage)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.6,
                ),
                child: CustomNetWorkImage(
                  imageUrl: url,
                  raduis: 8,
                  fit: BoxFit.contain,
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    const Icon(
                      Icons.image_not_supported_outlined,
                      size: 40,
                      color: AppColors.grayLight,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      LangKeys.noDiagramImage.tr(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.grayDarker,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
