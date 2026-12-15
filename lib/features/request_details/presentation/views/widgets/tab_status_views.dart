import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../config/request_details_style.dart';

/// لودينج محتوى التاب كله (أول تحميل)
class TabLoading extends StatelessWidget {
  const TabLoading({super.key}) : _top = 24;

  /// باقي الصفحات بتتجاب لوحدها، فبنعرض اللودينج ده تحت الجدول لحد ما تخلص
  const TabLoading.nextPage({super.key}) : _top = 12;

  final double _top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: _top),
    child: const Center(child: CustomLoading()),
  );
}

/// رسالة فشل تحميل التاب + إعادة المحاولة
class TabErrorRetry extends StatelessWidget {
  const TabErrorRetry({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red),
          ),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: onRetry, child: Text(LangKeys.retry.tr())),
        ],
      ),
    ),
  );
}

/// رسالة حالة (فاضي / مفيش نتائج / الطلب منتهي) بنفس شكل تنبيهات الويب
class TabNotice extends StatelessWidget {
  const TabNotice({
    super.key,
    required this.title,
    required this.message,
    this.success = false,
  });

  final String title;
  final String message;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final color = success ? const Color(0xff159447) : RequestDetailsColors.navy;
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
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 12,
                    color: RequestDetailsColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
