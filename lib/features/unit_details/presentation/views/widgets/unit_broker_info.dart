import 'package:easy_deal/main_imports.dart';

import 'broker_name_image_rate_selling.dart';

/// كارت الناشر: الصورة والاسم واللقب تحت الاسم
class UnitBrokerInfo extends StatelessWidget {
  const UnitBrokerInfo({
    super.key,
    required this.brokerName,
    required this.brokerImage,
    this.title,
  });

  final String? brokerName;
  final String? brokerImage;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(6.r),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6.r),
        color: AppColors.gray1,
      ),
      child: BrokerNameImageRateSelling(
        brokerName: brokerName,
        brokerImage: brokerImage,
        title: title,
      ),
    );
  }
}
