import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/course_provider.dart';
import '../screens/course_detail_page.dart';
import 'course_card.dart';

class AsyncCourseListSection extends StatelessWidget {
  final int? maxItems;

  const AsyncCourseListSection({super.key, this.maxItems});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();

    if (provider.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (provider.error != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3F3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF2B8B5)),
        ),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 32),
            const SizedBox(height: 8),
            Text(
              'Gagal memuat courses:\n${provider.error}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFF7F1D1D)),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => context.read<CourseProvider>().loadCourses(),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (provider.courses.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            'Belum ada data course.',
            style: TextStyle(color: Color(0xFF607D8B)),
          ),
        ),
      );
    }

    final items = maxItems != null
        ? provider.courses.take(maxItems!).toList()
        : provider.courses;

    return Column(
      children: [
        for (final course in items) ...[
          CourseCard(
            course: course,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CourseDetailPage(course: course),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
