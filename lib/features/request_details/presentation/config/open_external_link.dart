import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../main_imports.dart';

/// بيفتح الرابط في تطبيق خارجي، ولو مفتحش (أو الرابط غلط) بيظهر [errorKey]
/// (مفتاح ترجمة) في SnackBar.
Future<void> openExternalLink(
  BuildContext context,
  Uri? uri, {
  required String errorKey,
}) async {
  var opened = false;
  if (uri != null) {
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(errorKey.tr())));
  }
}
