import '../../../../../main_imports.dart';

/// تاج أزرق صغير (نوع الوحدة، المدينة...) في هيدر الطلب وشيت الوحدة
class RequestTag extends StatelessWidget {
  const RequestTag(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFDCEAFF),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF1234A6),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
