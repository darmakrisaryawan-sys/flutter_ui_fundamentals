import 'package:material_ui/material_ui.dart';

import '../widgets/async_course_list_section.dart';
import '../widgets/course_summary.dart';
import '../widgets/student_identity_banner.dart';

class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Courses')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          StudentIdentityBanner(),
          SizedBox(height: 14),
          CourseSummary(showReset: true),
          SizedBox(height: 16),
          AsyncCourseListSection(),
        ],
      ),
    );
  }
}
