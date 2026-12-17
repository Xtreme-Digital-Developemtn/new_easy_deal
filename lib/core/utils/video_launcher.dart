import 'package:easy_deal/core/extensions/log_util.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../lang/lang_keys.dart';

/// فتح فيديوهات دليل الاستخدام.
///
/// الفيديو بيتفتح في تطبيق يوتيوب أو المتصفح (`externalApplication`) بدل
/// مشغّل داخلي، عشان ما نضيفش مكتبة جديدة ولا نحمل مسؤولية التشغيل والجودة.
class VideoLauncher {
  const VideoLauncher._();

  static Future<void> open(BuildContext context, String url) async {
    // الـ messenger بياخد من الـ context قبل أي await، عشان ما نستخدمش
    // context بعد ما الشاشة تكون اتقفلت.
    final messenger = ScaffoldMessenger.of(context);
    final message = LangKeys.cannotOpenVideo.tr();

    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      _notify(messenger, message);
      return;
    }
    try {
      final launched =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        _notify(messenger, message);
      }
    } catch (e) {
      logSuccess('Video launch error: $e');
      _notify(messenger, message);
    }
  }

  static void _notify(ScaffoldMessengerState messenger, String message) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
