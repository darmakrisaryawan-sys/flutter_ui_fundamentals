import 'package:material_ui/material_ui.dart';

import '../widgets/async_course_list_section.dart';
import '../widgets/course_summary.dart';
import '../widgets/student_identity_banner.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Course Explorer v2')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          StudentIdentityBanner(),
          SizedBox(height: 14),
          CourseSummary(showReset: true),
          SizedBox(height: 14),
          AsyncCourseListSection(maxItems: 3),
        ],
      ),
    );
  }
}
