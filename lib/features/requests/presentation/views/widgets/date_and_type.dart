import '../../../../../main_imports.dart';

class DateAndType extends StatelessWidget {
  const DateAndType({super.key, required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    return Row(children: [Text(type, style: AppStyles.primary14Medium)]);
  }
}
