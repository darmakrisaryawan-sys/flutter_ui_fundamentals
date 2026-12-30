import 'package:material_ui/material_ui.dart';

import '../widgets/async_course_list_section.dart';
import '../widgets/course_summary.dart';
import '../widgets/student_identity_banner.dart';
import 'course_form_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Course Data Manager')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const StudentIdentityBanner(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFEAF7F3),
                foregroundColor: const Color(0xFF00796B),
                side: const BorderSide(color: Color(0xFFB2DFDB)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CourseFormPage(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text(
                'Tambah Course',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const CourseSummary(showReset: true),
          const SizedBox(height: 14),
          const AsyncCourseListSection(maxItems: 3),
        ],
      ),
    );
  }
}
