import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/course_provider.dart';
import '../screens/course_detail_page.dart';
import 'course_card.dart';
import 'error_view.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Pertemuan 7 - Tahap 5 : Loading, Error (ErrorView + Retry), Empty, dan Success state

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
      return ErrorView(
        message: provider.error!,
        onRetry: () => context.read<CourseProvider>().loadCourses(),
      );
    }

    if (provider.courses.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFC5D8EC)),
        ),
        child: const Column(
          children: [
            Icon(Icons.inbox_outlined, size: 40, color: Color(0xFF7B93AC)),
            SizedBox(height: 10),
            Text(
              'Data course belum tersedia',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF143A66),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Tambahkan data course baru atau tekan refresh untuk memuat ulang.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFF607D8B)),
            ),
          ],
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
