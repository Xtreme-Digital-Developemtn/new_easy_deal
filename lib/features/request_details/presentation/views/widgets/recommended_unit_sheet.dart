import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/shared_widgets/general_bottom_sheet.dart';
import '../../../../../core/utils/contact_launcher.dart';
import '../../../../../main_imports.dart';
import '../../../data/config/display_value.dart';
import '../../../data/config/recommended_fields.dart';
import '../../../data/models/recommended_model.dart';
import '../../config/request_details_style.dart';
import 'request_section.dart';
import 'request_tag.dart';

/// شيت تفاصيل الوحدة الموصى بها: بيتفتح من زرار "رؤية" في جدول التوصيات
/// وبيعرض باقي الحقول اللي مش ظاهرة في الجدول، كلها بالعربي، وأي حقل فاضي
/// أو صفر بيختفي هو وعنوانه.
class RecommendedUnitSheet extends StatelessWidget {
  const RecommendedUnitSheet({super.key, required this.item});

  final RecommendedData item;

  static Future<void> show(BuildContext context, RecommendedData item) {
    return StandardBottomSheet.show<void>(
      context: context,
      isScrollControlled: true,
      child: RecommendedUnitSheet(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHandle(),
            _buildHeader(context),
            const Divider(height: 1, color: RequestDetailsColors.divider),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _buildSections(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHandle() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Container(
        width: 44.w,
        height: 4.h,
        decoration: BoxDecoration(
          color: RequestDetailsColors.border,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  /// كود الوحدة + تاجات النوع والعملية والحالة
  Widget _buildHeader(BuildContext context) {
    final tags = [
      for (final key in const ['type', 'unitOperation', 'status'])
        ?_valueOf(context, key),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  LangKeys.unitTitle.tr(
                    namedArgs: {'code': item.displayUnitCode},
                  ),
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: RequestDetailsColors.navy,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, size: 22),
                color: RequestDetailsColors.label,
                tooltip: LangKeys.closeAction.tr(),
              ),
            ],
          ),
          if (tags.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final tag in tags) RequestTag(tag)],
            ),
        ],
      ),
    );
  }

  String? _valueOf(BuildContext context, String key) {
    final field = [
      ...RecommendedFields.highlights,
      for (final group in RecommendedFields.groups) ...group.fields,
    ].where((field) => field.key == key).firstOrNull;
    return field == null
        ? null
        : RecommendedFields.display(context, item.raw, field);
  }

  List<Widget> _buildSections(BuildContext context) {
    final raw = item.raw;
    final sections = [
      ..._section(
        LangKeys.keyDetails.tr(),
        fieldRows(context, raw, RecommendedFields.highlights),
      ),
      for (final group in RecommendedFields.groups)
        ..._section(group.title, fieldRows(context, raw, group.fields)),
      ..._section(LangKeys.contactInfo.tr(), _contactRows(context)),
    ];
    if (sections.isNotEmpty) return sections;

    return [
      Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Center(
          child: Text(
            LangKeys.noExtraUnitDetails.tr(),
            style: RequestDetailsStyles.rowLabel,
          ),
        ),
      ),
    ];
  }

  /// القسم اللي كل حقوله فاضية بيختفي هو وعنوانه والمسافة اللي بعده
  List<Widget> _section(String title, List<Widget?> rows) => [
    if (hasVisibleRows(rows)) ...[
      RequestSection(
        title: title,
        child: InfoCard(children: rows),
      ),
      SizedBox(height: 20.h),
    ],
  ];

  /// بيانات التواصل: الاسم صف عادي، والرقم بزراري اتصال وواتساب
  List<Widget?> _contactRows(BuildContext context) {
    final brokerPhone = DisplayValue.firstValid([
      item.broker?.phone,
      item.brokerUserPhone,
    ]);

    return [
      for (final field in RecommendedFields.contacts)
        _contactRow(
          field.label,
          RecommendedFields.display(context, item.raw, field),
          isPhone: field.kind == RecommendedFieldKind.phone,
        ),
      _contactRow(
        LangKeys.colBroker.tr(),
        DisplayValue.text(item.displayBrokerName),
      ),
      _contactRow(LangKeys.brokerPhone.tr(), brokerPhone, isPhone: true),
    ];
  }

  Widget? _contactRow(String title, String? value, {bool isPhone = false}) {
    if (value == null) return null;
    return isPhone
        ? _PhoneRow(title: title, phone: value)
        : InfoRow(title: title, value: value);
  }
}

/// صف رقم تليفون: الرقم نفسه + زرار اتصال وزرار واتساب بنفس الرقم
class _PhoneRow extends StatelessWidget {
  const _PhoneRow({required this.title, required this.phone});

  final String title;
  final String phone;

  @override
  Widget build(BuildContext context) {
    return InfoRowFrame(
      verticalPadding: 10,
      child: Row(
        children: [
          Expanded(child: Text(title, style: RequestDetailsStyles.rowLabel)),
          Flexible(
            child: Text(
              phone,
              textAlign: TextAlign.end,
              style: RequestDetailsStyles.rowValue,
            ),
          ),
          SizedBox(width: 8.w),
          _CircleAction(
            color: const Color(0xff092FA3),
            icon: const Icon(Icons.phone, size: 15, color: Colors.white),
            tooltip: LangKeys.call.tr(),
            onTap: () => ContactLauncher.call(context, phone),
          ),
          SizedBox(width: 6.w),
          _CircleAction(
            color: const Color(0xFF25D366),
            tooltip: LangKeys.whatsapp.tr(),
            icon: SvgPicture.asset(
              SvgImages.whatsapp,
              width: 15,
              height: 15,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
            ),
            onTap: () => ContactLauncher.whatsApp(context, phone),
          ),
        ],
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.color,
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final Color color;
  final Widget icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox.square(dimension: 30, child: Center(child: icon)),
        ),
      ),
    );
  }
}
