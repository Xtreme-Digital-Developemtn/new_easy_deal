import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/utils/contact_launcher.dart';
import '../../../../../main_imports.dart';
import '../../../data/config/display_value.dart';
import '../../view_model/request_details_cubit.dart';
import '../../view_model/request_details_states.dart';

/// الكروت الأربعة تحت الهيدر: المرسل، التاريخ، التليفون، وعدد الردود.
/// ظاهرة دايماً زي الويب.
class RequestInfoGrid extends StatelessWidget {
  const RequestInfoGrid({super.key});

  @override
  Widget build(BuildContext context) {
    // بيتبني تاني لما الردود تتحمل، عشان كارت "عدد الردود" بتاع العميل
    // بياخد إجمالي الردود من القائمة لو الطلب ما رجّعش numberOfReplies
    return BlocBuilder<RequestDetailsCubit, RequestDetailsStates>(
      buildWhen: (_, curr) =>
          curr is GetRequestDetailsSuccessState ||
          curr is GetRepliesSuccessState ||
          curr is UpdateRequestStatusSuccessState,
      builder: (context, _) => _buildGrid(context, _buildCards(context)),
    );
  }

  List<Widget> _buildCards(BuildContext context) {
    final cubit = context.read<RequestDetailsCubit>();
    final notAvailable = LangKeys.unavailable.tr();

    // الكارت مش بيعرض صاحب الطلب دايماً: getSender بيختار المرسل، ولو
    // مفيش عنصر مطابق الاسم والتليفون بيظهروا "غير متوفر".
    final sender = cubit.sender;
    final senderPhone = DisplayValue.text(sender?.phone);

    return [
      _RequestInfoCard(
        icon: Icons.person_outline,
        value: DisplayValue.text(sender?.name) ?? notAvailable,
        // اسم العميل لو role = client واسم الوسيط لو role = broker
        label: cubit.requestUserNameLabel,
      ),
      _RequestInfoCard(
        icon: Icons.calendar_month_outlined,
        value:
            DisplayValue.text(cubit.requestDetailsModel?.data?.createdAt) ??
            notAvailable,
        label: LangKeys.requestDate.tr(),
      ),
      _RequestInfoCard(
        icon: Icons.phone_outlined,
        value: senderPhone ?? notAvailable,
        label: LangKeys.phoneNumber.tr(),
        // ضغطة على الكارت تفتح شاشة الاتصال على طول برقم المرسل
        onTap: ContactLauncher.hasPhone(senderPhone)
            ? () => ContactLauncher.call(context, senderPhone)
            : null,
      ),
      _RequestInfoCard(
        icon: Icons.thumb_up_alt_outlined,
        value: '${cubit.repliesCountForCard}',
        label: LangKeys.tabReceivedReplies.tr(),
      ),
    ];
  }

  Widget _buildGrid(BuildContext context, List<Widget> cards) {
    final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4);

    // يقيس العرض المتاح فعلياً عشان الكروت تتظبط مع أي مسافات جانبية
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final crossAxisCount = maxWidth >= 560 ? 4 : 2;
        final spacing = 12.w;
        final cardWidth =
            (maxWidth - spacing * (crossAxisCount - 1)) / crossAxisCount;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: spacing,
          mainAxisSpacing: spacing,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: cardWidth / (132.h * textScale),
          children: cards,
        );
      },
    );
  }
}

class _RequestInfoCard extends StatelessWidget {
  const _RequestInfoCard({
    required this.icon,
    required this.value,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;

  /// لو موجود الكارت يبقى قابل للضغط (كارت رقم الهاتف بيفتح الاتصال)
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18.r);
    final isTappable = onTap != null;

    final card = Container(
      decoration: BoxDecoration(
        // الكارت القابل للضغط خلفيته على الـMaterial عشان الـripple يبان فوقها
        color: isTappable ? null : Colors.white,
        borderRadius: radius,
        border: Border.all(color: const Color(0xFFE1E4E8), width: 1.5),
      ),
      child: LayoutBuilder(builder: _buildContent),
    );
    if (!isTappable) return card;

    return Material(
      color: Colors.white,
      borderRadius: radius,
      child: InkWell(onTap: onTap, borderRadius: radius, child: card),
    );
  }

  Widget _buildContent(BuildContext context, BoxConstraints constraints) {
    final circleSize = (constraints.maxHeight * 0.38).clamp(32.0, 58.0);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: circleSize,
            height: circleSize,
            decoration: const BoxDecoration(
              color: Color(0xFFF0F4FF),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: circleSize * 0.52,
              color: const Color(0xFF28247F),
            ),
          ),
          SizedBox(height: 8.h),
          _buildFittedText(
            value,
            TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 4.h),
          _buildFittedText(
            label,
            TextStyle(
              fontSize: 13.sp,
              color: Colors.grey,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  /// سطر واحد بيصغر لو أطول من الكارت
  Widget _buildFittedText(String text, TextStyle style) {
    return Flexible(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: style,
        ),
      ),
    );
  }
}
