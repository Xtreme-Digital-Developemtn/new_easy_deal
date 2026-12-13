import 'package:flutter/material.dart';

import '../widgets/consultant_header.dart';
import '../widgets/contact_buttons.dart';
import '../widgets/consultation_form.dart';

class ConsultationView extends StatelessWidget {
  const ConsultationView({super.key, this.brokerPhone, this.brokerName});
  final String? brokerPhone;
  final String? brokerName;

  @override
  Widget build(BuildContext context) {
    // إزالة Scaffold/SingleChildScrollView المتداخلة داخل ListView - كانت تسبب '!_debugDoingThisLayout' و scrollExtent Infinity
    final phone = (brokerPhone ?? '').trim();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      // كان `Directionality(textDirection: TextDirection.rtl)` ثابت هنا:
      // الفورم كان بيفضل من اليمين لليسار في الواجهة الإنجليزية (الحقول
      // والـ hints متظبطة يمين). من غيره بياخد اتجاه التطبيق: RTL مع
      // العربي و LTR مع الإنجليزي.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConsultantHeader(brokerName: brokerName),
          // زراير الاتصال والواتساب بيظهروا بس لو فيه تليفون
          if (phone.isNotEmpty) ...[
            const SizedBox(height: 20),
            ContactButtons(brokerPhone: phone),
          ],
          const SizedBox(height: 22),
          const ConsultationForm(),
        ],
      ),
    );
  }
}