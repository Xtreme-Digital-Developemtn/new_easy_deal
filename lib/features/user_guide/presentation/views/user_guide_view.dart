import 'package:easy_deal/main_imports.dart';

import 'widgets/user_guide_view_body.dart';

class UserGuideView extends StatelessWidget {
  const UserGuideView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GlobalAppBar(title: LangKeys.userGuide),
      body: const UserGuideViewBody(),
    );
  }
}
