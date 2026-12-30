import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/course_provider.dart';
import '../widgets/course_card.dart';
import '../widgets/course_summary.dart';
import '../widgets/student_identity_banner.dart';
import 'course_detail_page.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Tahap 13  : Shared Favorites lintas screen

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final favoriteCourses = context.watch<CourseProvider>().favoriteCourses;

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const StudentIdentityBanner(),
          const SizedBox(height: 14),
          const CourseSummary(showReset: true),
          const SizedBox(height: 16),
          if (favoriteCourses.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFC5D8EC)),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 40,
                    color: Color(0xFF7B93AC),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Belum ada course favorit.',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF143A66),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tekan ikon hati pada halaman Home atau Courses untuk menambahkan.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Color(0xFF607D8B)),
                  ),
                ],
              ),
            )
          else
            for (final course in favoriteCourses) ...[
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
      ),
    );
  }
}
