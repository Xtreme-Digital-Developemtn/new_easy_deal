import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../../../requests/data/config/request_translations.dart';
import '../../../../requests/presentation/config/request_status_color.dart';
import '../../../data/config/city_display.dart';
import '../../../data/config/display_value.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';
import 'request_tag.dart';

class RequestHeader extends StatelessWidget {
  const RequestHeader({super.key, this.requestId});

  /// رقم الطلب اللي جاي من الكارت — بيتعرض لو الـAPI ما رجّعش id
  final int? requestId;

  @override
  Widget build(BuildContext context) {
    /// الهيدر بيتبني جوه BlocBuilder عشان شارة الحالة تتحدّث فوراً بعد
    /// تغيير الحالة. من غير كده الويدجت الـconst مابتتبنيش تاني أصلاً.
    return BlocBuilder<RequestDetailsCubit, RequestDetailsStates>(
      buildWhen: (_, curr) =>
          curr is GetRequestDetailsSuccessState ||
          curr is UpdateRequestStatusSuccessState ||
          curr is MakeUnitSuccessState,
      builder: (context, _) => _buildHeader(context),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final details = context
        .read<RequestDetailsCubit>()
        .requestDetailsModel
        ?.data;
    final isArabic = context.isArabic;

    final title = DisplayValue.mapped(
      details?.type,
      (raw) => RequestTranslations.type(raw, isArabic),
    );
    final status = DisplayValue.mapped(
      details?.status,
      (raw) => RequestTranslations.status(raw, isArabic),
    );
    final displayedId = DisplayValue.text(details?.id ?? requestId);

    /// الصف الأول: نطاق التخصص ونوع الوحدة
    final firstRowTags = [
      ?DisplayValue.mapped(
        details?.specializationScope,
        (raw) => RequestTranslations.specializationScope(raw, isArabic),
      ),
      ?DisplayValue.mapped(
        details?.unit,
        (raw) => RequestTranslations.unit(raw, isArabic),
      ),
    ];

    /// الصف الثاني: المدينة بس — العنوان التفصيلي اتشال من العرض
    final secondRowTags = [
      ?CityDisplay.nameOf(context, details?.locations?.firstOrNull?.city),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
      decoration: BoxDecoration(color: AppColors.primaryDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          if (title != null) ...[
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 12),
          ],
          // الحالة ورقم الطلب: كل واحد بيختفي لو مفيش قيمة صالحة
          if (status != null || displayedId != null) ...[
            Row(
              children: [
                if (status != null)
                  _StatusBadge(
                    label: status,
                    color: requestStatusColor(details?.status),
                  ),
                if (status != null && displayedId != null)
                  const SizedBox(width: 10),
                if (displayedId != null)
                  Expanded(child: _RequestNumber(id: displayedId)),
              ],
            ),
            const SizedBox(height: 12),
          ],
          if (firstRowTags.isNotEmpty) _buildTags(firstRowTags),
          if (firstRowTags.isNotEmpty && secondRowTags.isNotEmpty)
            const SizedBox(height: 7),
          if (secondRowTags.isNotEmpty) _buildTags(secondRowTags),
        ],
      ),
    );
  }

  Widget _buildTags(List<String> tags) => Wrap(
    spacing: 6,
    runSpacing: 7,
    children: [for (final tag in tags) RequestTag(tag)],
  );
}

class _RequestNumber extends StatelessWidget {
  const _RequestNumber({required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return Text(
      '${LangKeys.requestNumber.tr()}: $id',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.85),
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// شارة الحالة فوق الهيدر الكحلي: خلفية بيضا عشان اللون يبان على الكحلي
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
