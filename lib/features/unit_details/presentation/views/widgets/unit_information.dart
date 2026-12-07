import 'package:easy_deal/features/add_property/data/config/ap_fields.dart';
import 'package:easy_deal/features/add_property/data/config/ap_option_item.dart';
import 'package:easy_deal/features/add_property/data/config/ap_options.dart';
import 'package:easy_deal/core/helpers/number_localization.dart';
import 'package:easy_deal/main_imports.dart';
import 'package:easy_localization/easy_localization.dart';

/// Renders every field the API sent for the unit, skipping keys whose value is
/// null / empty / zero and keys that are already shown elsewhere on the screen
/// (gallery, broker card, price header, features, description, map...).
class UnitInformation extends StatelessWidget {
  const UnitInformation({super.key, required this.data});

  /// The raw API payload for the unit (see `Data.raw`).
  final Map<String, dynamic>? data;

  /// Keys rendered by other widgets of the unit-details screen, or purely
  /// technical keys that mean nothing to the end user.
  ///
  /// المفاتيح التقنية (id / createdAt / gallery / broker / type / city ... إلخ)
  /// مش محتاجة تتكتب هنا: الحارس في [_labelOf] بيخفي أي مفتاح مالوش label
  /// معروف، عشان اسمه الإنجليزي ما يطلعش في الواجهة. اللي هنا بس اللي عنده
  /// label وبرضه مش المفروض يظهر في الشبكة.
  ///
  /// Keys are matched after [_normalizeKey], so a snake_case key sent by the
  /// API (`owner_phone`) matches its camelCase entry here.
  static const Set<String> _hiddenKeys = {
    // خصوصية / ترقيم داخلي — مش بتتعرض للمستخدم النهائي
    'ownerName', 'ownerPhone', 'unitNumber', 'buildingNumber',
    'detailedAddress',
    // منع التكرار — معروضة في أقسام تانية على نفس الشاشة
    'notes', // قسم الوصف
    'otherAccessories', // قسم المميزات
    'otherSubAreas', // فوق صورة الوحدة
    'referenceCode', 'modelCode', 'unitCode', // هيدر الصفحة
  };

  /// الحقول الأساسية اللي المستخدم بيدوّر عليها دايمًا: بتتعرض في أول الشبكة
  /// بالترتيب المكتوب هنا، قبل باقي الحقول اللي بعتها الـ API.
  ///
  /// ده ترتيب أولوية بس — مش ضمان ظهور: الحقل الفاضي (null أو نص فاضي) بيختفي
  /// زي أي حقل تاني، ومفيش «لا يوجد» بتتعرض بدله. شوف [_formatValue].
  static const List<String> _alwaysShownKeys = [
    'unitArea',
    'numberOfRooms',
    'numberOfBathrooms',
    'floor',
    'unitDesign',
    'finishingType',
    'deliveryStatus',
    'deliveryDate',
    'view',
  ];

  /// Values that get the currency suffix.
  static const Set<String> _moneyKeys = {
    'dailyRent', 'monthlyRent', 'pricePerMeterInCash', 'totalPriceInCash',
    'pricePerMeterInInstallment', 'totalPriceInInstallment', 'insuranceValue',
    'otherExpensesValue', 'requestedOver',
  };

  /// المفاتيح اللي قيمة صفر فيها معناها «مش مدخَلة» فتختفي. أي مفتاح تاني
  /// الصفر فيه قيمة حقيقية (الدور الأرضي = 0، عدد حمامات = 0) فبيتعرض عادي.
  static const Set<String> _hideWhenZeroKeys = {
    ..._moneyKeys,
    'unitArea',
  };

  /// Labels for keys that have no entry in [ApFields.meta], keyed by the
  /// normalized (camelCase) key — see [_normalizeKey].
  static const Map<String, ApText> _extraLabels = {
    'modelCode': ApText('الرقم المرجعي', 'Reference Number'),
    'referenceCode': ApText('الرقم المرجعي', 'Reference Number'),
    'unitCode': ApText('الرقم المرجعي', 'Reference Number'),
    'unitArea': ApText('المساحة', 'Area'),
    'otherSubAreas': ApText('المناطق الفرعية', 'Other Sub Areas'),
    'unitOperation': ApText('نوع العملية', 'Operation'),
    'compoundType': ApText('نوع الكمبوند', 'Compound Type'),
    'projectName': ApText('اسم المشروع', 'Project Name'),
    'developerName': ApText('اسم المطور', 'Developer Name'),
    'publishedAt': ApText('تاريخ النشر', 'Published At'),
    'brokerUserFullName': ApText('اسم الوسيط', 'Broker Name'),
    'brokerName': ApText('اسم الوسيط', 'Broker Name'),
    'adType': ApText('نوع الإعلان', 'Ad Type'),
    'adStatus': ApText('حالة الإعلان', 'Ad Status'),
    'expiresAt': ApText('تاريخ الانتهاء', 'Expires At'),
    'rentPeriod': ApText('مدة الإيجار', 'Rent Period'),
    'rentStartDate': ApText('تاريخ بداية الإيجار', 'Rent Start Date'),
    'rentEndDate': ApText('تاريخ نهاية الإيجار', 'Rent End Date'),
    'otherExpensesValue': ApText('قيمة المصاريف الأخرى', 'Other Expenses Value'),
    // 'ownerName': ApText('اسم المالك', 'Owner Name'),
  };

  /// `broker_user_full_name` -> `brokerUserFullName`, so a key resolves to the
  /// same label whichever casing the backend sends it in.
  static String _normalizeKey(String key) {
    if (!key.contains('_')) return key;
    final parts = key.split('_').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return key;
    return parts.first +
        parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
  }

  @override
  Widget build(BuildContext context) {
    final entries = _buildEntries(context);
    if (entries.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(12.r),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        color: AppColors.gray1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LangKeys.unitInformation.tr(),
            style: AppStyles.blueDark14Bold,
          ),
          Gap(16.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 1.9,
            ),
            itemCount: entries.length,
            itemBuilder: (context, index) => _buildInfoItem(
              name: entries[index].key,
              value: entries[index].value,
            ),
          ),
        ],
      ),
    );
  }

  /// Flattens the raw payload (plus `additionalDetails`) into label/value pairs,
  /// keeping the order the API sent them in.
  List<MapEntry<String, String>> _buildEntries(BuildContext context) {
    final isArabic = context.isArabic;
    final raw = data;
    if (raw == null) return const [];

    final flat = <String, dynamic>{};
    raw.forEach((key, value) {
      // الـ API ممكن تبعت الحاوية camelCase (`additionalDetails`) أو
      // snake_case (`additional_details`) — نقلب الاتنين بنفس الحقول جوه.
      if (_normalizeKey(key) == 'additionalDetails') {
        if (value is Map) {
          value.forEach((k, v) => flat['$k'] = v);
        }
      } else {
        flat[key] = value;
      }
    });

    // المفاتيح بصيغة موحّدة (camelCase) عشان البحث فيها يشتغل مهما كانت
    // الصيغة اللي بعتها الـ API.
    final normalized = <String, dynamic>{};
    flat.forEach((k, v) => normalized[_normalizeKey(k)] = v);

    final entries = <MapEntry<String, String>>[];

    // «الطابق» بيجي نوع (أرضي / الطابق الأخير / متكرر) و«رقم الدور» بيجي
    // منفصل في floorNumber — بنضم الرقم جنب النوع في خانة واحدة:
    // «متكرر (3)» بدل خانتين منفصلتين.
    final floorNumberText =
        _formatValue('floorNumber', normalized['floorNumber'], isArabic);
    final floorText = _formatValue('floor', normalized['floor'], isArabic);
    final floorMerged = floorText != null && floorNumberText != null;

    String? textOf(String key) {
      if (key == 'floor' && floorMerged) return '$floorText ($floorNumberText)';
      return _formatValue(key, normalized[key], isArabic);
    }

    // أولًا الحقول الأساسية بترتيب ثابت — نعرضها فقط إذا كانت قيمتها غير فاضية
    for (final key in _alwaysShownKeys) {
      final label = _labelOf(key, isArabic);
      if (label == null) continue;
      final text = normalized.containsKey(key) ? textOf(key) : null;
      if (text == null) continue;
      entries.add(MapEntry(label, text));
    }

    // وبعدين باقي الحقول اللي بعتها الـ API، بترتيبها، والفاضي منها يتخفي
    normalized.forEach((key, value) {
      if (_hiddenKeys.contains(key)) return;
      if (_alwaysShownKeys.contains(key)) return;
      // الرقم اتعرض جوه خانة «الطابق» — ما يتكررش لوحده.
      // لو مفيش نوع طابق بيفضل ظاهر بخانته «رقم الدور» عشان ما تضيعش القيمة.
      if (key == 'floorNumber' && floorMerged) return;
      final label = _labelOf(key, isArabic);
      // No known label -> the key itself would leak into the UI in English.
      if (label == null) return;
      final text = _formatValue(key, value, isArabic);
      if (text == null) return;
      entries.add(MapEntry(label, text));
    });
    return entries;
  }

  /// The localized label, or `null` when the key has no label at all — such a
  /// field is skipped instead of being shown with its raw English key name.
  String? _labelOf(String key, bool isArabic) {
    final extra = _extraLabels[key];
    if (extra != null) return extra.value(isArabic);
    return ApFields.meta[key]?.label.value(isArabic);
  }

  /// Returns the display text, or `null` when the value is empty / zero and the
  /// field should be hidden altogether.
  String? _formatValue(String key, dynamic value, bool isArabic) {
    if (value == null) return null;

    if (value is bool) {
      return value ? (isArabic ? 'نعم' : 'Yes') : (isArabic ? 'لا' : 'No');
    }

    if (value is Map) {
      // الـ API بتبعت الأسماء أحيانًا snake_case وأحيانًا camelCase، فبنجرب
      // الاتنين قبل ما نرجع لـ `name`، عشان نوع الطابق (أرضي/متكرر) ما يضيعش
      // وبالتالي رقم الدور يفضل متعرض جنبه.
      final name = isArabic
          ? (value['name_ar'] ?? value['nameAr'] ?? value['name'])
          : (value['name_en'] ?? value['nameEn'] ?? value['name']);
      return _formatValue(key, name, isArabic);
    }

    if (value is List) {
      final parts = value
          .map((e) => _formatValue(key, e, isArabic))
          .whereType<String>()
          .toList();
      return parts.isEmpty ? null : parts.join(LangKeys.listSeparator.tr());
    }

    if (value is num) {
      if (value == 0 && _hideWhenZeroKeys.contains(key)) return null;
      return _withUnit(key, _withCurrency(key, _formatNumber(value, isArabic)));
    }

    final text = value.toString().trim();
    if (text.isEmpty) return null;

    final asNumber = num.tryParse(text);
    if (asNumber != null) {
      if (asNumber == 0 && _hideWhenZeroKeys.contains(key)) return null;
      return _withUnit(key, _withCurrency(key, _formatNumber(asNumber, isArabic)));
    }

    // ISO timestamps -> plain date
    final date = DateTime.tryParse(text);
    if (date != null && text.length >= 10 && text.contains('-')) {
      return DateFormat('yyyy-MM-dd').format(date);
    }

    return ApOptions.label(text, isArabic);
  }

  String _withCurrency(String key, String number) =>
      _moneyKeys.contains(key) ? '$number ${LangKeys.egp.tr()}' : number;

  String _withUnit(String key, String value) =>
      key == 'unitArea' ? '$value ${LangKeys.squareMeter.tr()}' : value;

  String _formatNumber(num value, bool isArabic) {
    return NumberLocalization.format(value, isArabic ? 'ar' : 'en');
  }

  Widget _buildInfoItem({required String name, required String value}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        color: AppColors.white,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: AppStyles.blueDark14Bold,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 4.h),
          Text(
            name,
            style: AppStyles.gray10Medium,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
