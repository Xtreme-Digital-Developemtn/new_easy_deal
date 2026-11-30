import 'package:easy_deal/main_imports.dart';

class SuccessPartnerItem extends StatelessWidget {
  const SuccessPartnerItem({super.key, required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.withValues(alpha: .2)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36.r),
        child: Padding(
          padding: EdgeInsets.all(8.r),
          child: Image.asset(
            image,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) {
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
