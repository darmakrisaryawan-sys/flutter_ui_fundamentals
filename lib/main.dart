import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'course_provider.dart';
import 'models/course.dart';
import 'repositories/course_repository.dart';
import 'services/course_service.dart';

const String studentName = 'Made Darma Krisaryawan';
const String studentId = '2415051081';

/*
==============================================================================
TAHAP 11 - PROVIDER UNTUK ASYNC STATE (loading, success, error)
==============================================================================
- Data course tidak lagi hardcoded di `main.dart`.
- Alur data: `assets/data/student_data.json` -> `CourseService` ->
  `CourseRepository` -> `CourseProvider.loadCourses()` -> UI.
- UI menampilkan `CircularProgressIndicator` saat `isLoading == true`, pesan
  error + tombol `Coba Lagi` saat `error != null`, dan daftar course saat sukses.
==============================================================================
*/

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final courseService = CourseService();
  final courseRepository = CourseRepository(courseService);

  runApp(
    ChangeNotifierProvider(
      create: (_) => CourseProvider(courseRepository)..loadCourses(),
      child: const CourseExplorerApp(),
    ),
  );
}

class CourseExplorerApp extends StatelessWidget {
  const CourseExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1565C0);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Course Explorer',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
          primary: primaryBlue,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F9FC),
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      home: const MainNavigationPage(),
    );
  }
}

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  // Local state: tab navigasi aktif cukup dikelola setState() di widget ini.
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    const pages = [
      HomeScreen(),
      CoursesScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFD6E4F0))),
        ),
        child: NavigationBar(
          backgroundColor: const Color(0xFFEAF2FA),
          indicatorColor: const Color(0xFF1565C0).withValues(alpha: 0.14),
          selectedIndex: currentIndex,
          onDestinationSelected: (index) => setState(() => currentIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: Color(0xFF1565C0)),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book, color: Color(0xFF1565C0)),
              label: 'Courses',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: Color(0xFF1565C0)),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class StudentIdentityBanner extends StatelessWidget {
  const StudentIdentityBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD0E1F2)),
      ),
      child: const Text(
        '$studentId • $studentName',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: Color(0xFF143A66),
        ),
      ),
    );
  }
}

class CourseSummary extends StatelessWidget {
  final bool showReset;

  const CourseSummary({
    super.key,
    this.showReset = false,
  });

  @override
  Widget build(BuildContext context) {
    // context.watch<CourseProvider>(): membaca jumlah courses & favorites secara reaktif.
    final provider = context.watch<CourseProvider>();
    final totalCourses = provider.courses.length;
    final favoriteCount = provider.favoriteCount;

    return Row(
      children: [
        Expanded(
          child: _SummaryBox(label: 'Courses', value: '$totalCourses'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryBox(
            label: 'Favorites',
            value: '$favoriteCount',
            trailing: (showReset && favoriteCount > 0)
                ? TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () {
                      context.read<CourseProvider>().clearFavorites();
                    },
                    child: const Text(
                      'Reset',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;

  const _SummaryBox({
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC5D8EC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF4A6583),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF143A66),
            ),
          ),
        ],
      ),
    );
  }
}

// Helper reusable untuk menampilkan kondisi loading, error, atau success list.
class _AsyncCourseListSection extends StatelessWidget {
  final int? maxItems;

  const _AsyncCourseListSection({this.maxItems});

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
          CourseCard(course: course),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Course Explorer')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          StudentIdentityBanner(),
          SizedBox(height: 14),
          CourseSummary(showReset: true),
          SizedBox(height: 14),
          _AsyncCourseListSection(maxItems: 3),
        ],
      ),
    );
  }
}

class CourseCard extends StatefulWidget {
  final Course course;

  const CourseCard({super.key, required this.course});

  @override
  State<CourseCard> createState() => _CourseCardState();
}

class _CourseCardState extends State<CourseCard> {
  // Local state: expand/collapse hanya memengaruhi satu kartu ini.
  bool _isExpanded = false;

  Color _statusColor(String status) {
    switch (status) {
      case 'done':
        return const Color(0xFF00796B);
      case 'active':
        return const Color(0xFF1565C0);
      default:
        return const Color(0xFF607D8B);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFC5D8EC)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _isExpanded = !_isExpanded),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.course.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF143A66),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.course.status,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _statusColor(widget.course.status),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Consumer<CourseProvider>(
                    builder: (context, provider, child) {
                      final isFav = provider.isFavorite(widget.course.code);
                      return IconButton(
                        tooltip: isFav
                            ? 'Hapus dari favorit'
                            : 'Tambah ke favorit',
                        onPressed: () {
                          context
                              .read<CourseProvider>()
                              .toggleFavorite(widget.course.code);
                        },
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav
                              ? Colors.redAccent
                              : const Color(0xFF7B93AC),
                        ),
                      );
                    },
                  ),
                ],
              ),
              if (_isExpanded) ...[
                const Divider(height: 16, color: Color(0xFFE3ECF5)),
                Text(
                  'Kode: ${widget.course.code} • ${widget.course.credits} SKS • Status: ${widget.course.status}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF4A6583),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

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
          _AsyncCourseListSection(),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: const [
            StudentIdentityBanner(),
            SizedBox(height: 24),
            CircleAvatar(
              radius: 40,
              backgroundColor: Color(0xFFEAF2FA),
              child: Icon(Icons.person, size: 44, color: Color(0xFF1565C0)),
            ),
            SizedBox(height: 12),
            Text(
              studentName,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF143A66),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'NIM: $studentId',
              style: TextStyle(color: Color(0xFF4A6583)),
            ),
            SizedBox(height: 20),
            CourseSummary(),
          ],
        ),
      ),
    );
  }
}
