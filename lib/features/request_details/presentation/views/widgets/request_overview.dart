import '../../../../../main_imports.dart';
import '../../../data/models/request_details_model.dart';
import '../../view_model/request_details_cubit.dart';
import 'additional_information_section.dart';
import 'address_information_section.dart';
import 'basic_information_section.dart';
import 'financial_notes_section.dart';
import 'location_details_section.dart';
import 'media_gallery_section.dart';
import 'property_details_section.dart';
import 'request_information_section.dart';
import 'status_information_section.dart';

/// تاب "نظرة عامة": أقسام بيانات الطلب.
class RequestOverview extends StatelessWidget {
  const RequestOverview({super.key, required this.data});

  final Data? data;

  /// القسم اللي كل حقوله فاضية بيختفي هو وعنوانه والـDivider والمسافة
  /// اللي بعده، فالترتيب والـLayout بيفضلوا مظبوطين.
  List<Widget> _sections(BuildContext context) {
    final attributes = data?.attributes;
    // الحقول الحساسة مش بتتحسب لو المستخدم مالوش صلاحية يشوفها
    final canViewSensitive = context
        .read<RequestDetailsCubit>()
        .canViewSensitiveAttributes;

    return [
      // المعلومات الأساسية ظاهرة دايماً
      BasicInformationSection(data: data),
      if (LocationDetailsSection.hasData(data))
        LocationDetailsSection(data: data),
      if (AddressInformationSection.hasData(
        data,
        canViewSensitiveAttributes: canViewSensitive,
      ))
        AddressInformationSection(
          data: data,
          canViewSensitiveAttributes: canViewSensitive,
        ),
      if (PropertyDetailsSection.hasData(
        context,
        attributes,
        canViewSensitiveAttributes: canViewSensitive,
      ))
        PropertyDetailsSection(
          attributes: attributes,
          canViewSensitiveAttributes: canViewSensitive,
        ),
      if (StatusInformationSection.hasData(context, attributes))
        StatusInformationSection(attributes: attributes),
      if (AdditionalInformationSection.hasData(context, attributes))
        AdditionalInformationSection(attributes: attributes),
      if (FinancialNotesSection.hasData(
        context,
        attributes,
        requestType: data?.type,
      ))
        FinancialNotesSection(attributes: attributes, requestType: data?.type),
      if (MediaGallerySection.hasData(data)) MediaGallerySection(data: data),
      if (RequestInformationSection.hasData(data))
        RequestInformationSection(data: data),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final sections = _sections(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, section) in sections.indexed) ...[
            if (i != 0) const SizedBox(height: 24),
            section,
          ],
        ],
      ),
    );
  }
}
