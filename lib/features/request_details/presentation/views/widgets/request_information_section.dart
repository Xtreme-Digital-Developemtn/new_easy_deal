import 'package:easy_deal/core/helpers/app_date.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_deal/features/request_details/data/config/display_value.dart';
import 'package:easy_deal/features/request_details/data/models/request_details_model.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_section.dart';

import '../../../../../main_imports.dart';

class RequestInformationSection extends StatelessWidget {
  const RequestInformationSection({super.key, this.data});

  final Data? data;

  /// كانت أسماء الشهور إنجليزية ثابتة، فتاريخ إنشاء الطلب كان بيفضل
  /// إنجليزي في الواجهة العربية.
  static String? _formatDate(String? raw) {
    final value = DisplayValue.text(raw);
    if (value == null) return null;
    return AppDate.medium(value, fallback: value);
  }

  static List<Widget?> _rows(Data? data) => [
        optionalInfoRow(
          title: LangKeys.requestId.tr(),
          value: DisplayValue.text(data?.id),
        ),
        optionalInfoRow(
          title: LangKeys.dateOfCreation.tr(),
          value: _formatDate(data?.createdAt),
        ),
      ];

  static bool hasData(Data? data) => hasVisibleRows(_rows(data));

  @override
  Widget build(BuildContext context) {
    return RequestSection(
      title: LangKeys.requestInformation.tr(),
      child: InfoCard(children: _rows(data)),
    );
  }
}
