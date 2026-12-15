import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';

/// رسالة فشل تحميل الطلبات + زرار إعادة التحميل.
class RequestsErrorView extends StatelessWidget {
  const RequestsErrorView({
    super.key,
    required this.message,
    required this.onReload,
  });

  final String message;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            style: AppStyles.gray14Medium,
            textAlign: TextAlign.center,
          ),
          Gap(16.h),
          CustomButton(onPressed: onReload, text: LangKeys.reload.tr()),
        ],
      ),
    );
  }
}
