import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/helpers/app_date.dart';
import '../../../../../main_imports.dart';
import '../../../data/config/display_value.dart';
import '../../../data/models/request_details_model.dart';
import 'request_section.dart';

/// معلومات الطلب: تاريخ الإنشاء بس (رقم الطلب ظاهر في الهيدر)
class RequestInformationSection extends StatelessWidget {
  const RequestInformationSection({super.key, this.data});

  final Data? data;

  /// كانت أسماء الشهور إنجليزية ثابتة، فتاريخ إنشاء الطلب كان بيفضل
  /// إنجليزي في الواجهة العربية.
  static String? _createdAt(Data? data) {
    final value = DisplayValue.text(data?.createdAt);
    return value == null ? null : AppDate.medium(value, fallback: value);
  }

  static bool hasData(Data? data) => _createdAt(data) != null;

  @override
  Widget build(BuildContext context) {
    return RequestSection(
      title: LangKeys.requestInformation.tr(),
      child: InfoCard(
        children: [
          optionalInfoRow(
            title: LangKeys.dateOfCreation.tr(),
            value: _createdAt(data),
          ),
        ],
      ),
    );
  }
}
