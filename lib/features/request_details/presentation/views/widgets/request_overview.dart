import 'package:easy_deal/features/request_details/data/models/request_details_model.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/address_information_section.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/property_details_section.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/request_information_section.dart';
import 'package:easy_deal/features/request_details/presentation/views/widgets/status_information_section.dart';

import '../../../../../main_imports.dart';
import '../../view_model/request_details_cubit.dart';
import 'additional_information_section.dart';
import 'basic_information_section.dart';
import 'financial_notes_section.dart';
import 'location_details_section.dart';
import 'media_gallery_section.dart';
import 'suggestions_section.dart';

class RequestOverview extends StatelessWidget {
  const RequestOverview({super.key, this.data});

  /// Pass [data] explicitly - if null it will be resolved from cubit
  final Data? data;

  @override
  Widget build(BuildContext context) {
    // Resolve real data from model: prefers explicit param, falls back to cubit
    final resolved = data ?? context.read<RequestDetailsCubit>().requestDetailsModel?.data;
    final canViewSensitiveAttributes =
        context.read<RequestDetailsCubit>().canViewSensitiveAttributes;

    /// القسم اللي كل حقوله فاضية بيختفي هو وعنوانه والـDivider والمسافة
    /// اللي بعده، فالترتيب والـLayout بيفضلوا مظبوطين.
    final sections = <Widget>[
      // المعلومات الأساسية ظاهرة دايماً
      BasicInformationSection(data: resolved),
      if (LocationDetailsSection.hasData(context, resolved))
        LocationDetailsSection(data: resolved),
      // معلومات العنوان: بتظهر لو حقل واحد على الأقل ظاهر، والعنوان التفصيلي
      // مش بيتحسب لو المستخدم مالوش صلاحية يشوفه.
      if (AddressInformationSection.hasData(resolved,
          canViewSensitiveAttributes: canViewSensitiveAttributes))
        AddressInformationSection(
          data: resolved,
          canViewSensitiveAttributes: canViewSensitiveAttributes,
        ),
      if (PropertyDetailsSection.hasData(context, resolved?.attributes,
          canViewSensitiveAttributes: canViewSensitiveAttributes))
        PropertyDetailsSection(
          attributes: resolved?.attributes,
          canViewSensitiveAttributes: canViewSensitiveAttributes,
        ),
      if (StatusInformationSection.hasData(context, resolved?.attributes))
        StatusInformationSection(attributes: resolved?.attributes),
      if (AdditionalInformationSection.hasData(context, resolved?.attributes))
        AdditionalInformationSection(attributes: resolved?.attributes),
      if (FinancialNotesSection.hasData(context, resolved?.attributes,
          requestType: resolved?.type))
        FinancialNotesSection(
          attributes: resolved?.attributes,
          requestType: resolved?.type,
        ),
      if (MediaGallerySection.hasData(resolved))
        MediaGallerySection(data: resolved),
      if (SuggestionsSection.hasData(resolved?.attributes))
        SuggestionsSection(attributes: resolved?.attributes),
      if (RequestInformationSection.hasData(resolved))
        RequestInformationSection(data: resolved),
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < sections.length; i++) ...[
            if (i != 0) const SizedBox(height: 24),
            sections[i],
          ],
        ],
      ),
    );
  }
}
