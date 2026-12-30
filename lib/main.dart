import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'course_provider.dart';

const String studentName = 'Made Darma Krisaryawan';
const String studentId = '2415051081';

/*
==============================================================================
TAHAP 7 - context.watch(), context.read(), DAN Consumer
==============================================================================
- context.watch<CourseProvider>() : dipakai di `CourseSummary` untuk membaca
  jumlah favorit secara reaktif (auto-rebuild saat `notifyListeners()` dipanggil).
- context.read<CourseProvider>()  : dipakai di callback `onPressed` tombol
  favorit dan tombol `Reset` karena hanya memicu aksi tanpa listen/rebuild.
- Consumer<CourseProvider>        : membungkus area kecil UI (ikon favorit pada
  `CourseCard`) agar hanya ikon tersebut yang rebuild saat status favorit berubah.
==============================================================================
*/

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CourseProvider(),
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

class Course {
  final String id;
  final String title;
  final String category;
  final String status;
  final String description;
  final IconData icon;

  const Course({
    required this.id,
    required this.title,
    required this.category,
    required this.status,
    required this.description,
    required this.icon,
  });
}

const List<Course> courseList = [
  Course(
    id: 'MOB01',
    title: 'Git & GitHub',
    category: 'Version Control',
    status: 'done',
    description: 'Mempelajari version control, branching, commit, dan kolaborasi repository GitHub.',
    icon: Icons.merge_type,
  ),
  Course(
    id: 'MOB02',
    title: 'Dart Fundamentals',
    category: 'Programming',
    status: 'done',
    description: 'Mempelajari variabel, fungsi, class, collection, dan dasar pemrograman Dart.',
    icon: Icons.code,
  ),
  Course(
    id: 'MOB03',
    title: 'Flutter UI Fundamentals',
    category: 'Mobile Development',
    status: 'active',
    description: 'Mempelajari widget Flutter, layout responsif, navigasi, dan interaksi pengguna.',
    icon: Icons.phone_android,
  ),
  Course(
    id: 'MOB04',
    title: 'Navigation',
    category: 'Mobile Development',
    status: 'planned',
    description: 'Mempelajari perpindahan halaman, passing data antar screen, dan navigasi adaptif.',
    icon: Icons.alt_route,
  ),
  Course(
    id: 'MOB05',
    title: 'State Management',
    category: 'Architecture',
    status: 'planned',
    description: 'Mempelajari local state, shared state, Provider, dan arsitektur aplikasi Flutter.',
    icon: Icons.layers_outlined,
  ),
];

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
    // Tidak ada lagi prop drilling favoriteIds/callback ke setiap screen!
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

// Widget ringkasan Courses & Favorites menggunakan context.watch() dan context.read().
class CourseSummary extends StatelessWidget {
  final int totalCourses;
  final bool showReset;

  const CourseSummary({
    super.key,
    required this.totalCourses,
    this.showReset = false,
  });

  @override
  Widget build(BuildContext context) {
    // context.watch<CourseProvider>(): mendengarkan perubahan favoriteCount
    // sehingga kotak Favorites otomatis rebuild saat state berubah.
    final favoriteCount = context.watch<CourseProvider>().favoriteCount;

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
                    // context.read<CourseProvider>(): hanya memanggil aksi, tanpa listen.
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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final previewCourses = courseList.take(3).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Course Explorer')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const StudentIdentityBanner(),
          const SizedBox(height: 14),
          CourseSummary(
            totalCourses: courseList.length,
            showReset: true,
          ),
          const SizedBox(height: 14),
          for (final course in previewCourses) ...[
            CourseCard(course: course),
            const SizedBox(height: 10),
          ],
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
                  // Consumer<CourseProvider>: membatasi area rebuild hanya pada ikon favorit.
                  Consumer<CourseProvider>(
                    builder: (context, provider, child) {
                      final isFav = provider.isFavorite(widget.course.id);
                      return IconButton(
                        tooltip: isFav
                            ? 'Hapus dari favorit'
                            : 'Tambah ke favorit',
                        // context.read<CourseProvider>(): memicu aksi di onPressed tanpa listen.
                        onPressed: () {
                          context
                              .read<CourseProvider>()
                              .toggleFavorite(widget.course.id);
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
                  widget.course.description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF3E5670),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Kode: ${widget.course.id} • Kategori: ${widget.course.category}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF607D8B),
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
        children: [
          const StudentIdentityBanner(),
          const SizedBox(height: 14),
          CourseSummary(
            totalCourses: courseList.length,
            showReset: true,
          ),
          const SizedBox(height: 16),
          for (final course in courseList) ...[
            CourseCard(course: course),
            const SizedBox(height: 10),
          ],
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
          children: [
            const StudentIdentityBanner(),
            const SizedBox(height: 24),
            const CircleAvatar(
              radius: 40,
              backgroundColor: Color(0xFFEAF2FA),
              child: Icon(Icons.person, size: 44, color: Color(0xFF1565C0)),
            ),
            const SizedBox(height: 12),
            const Text(
              studentName,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF143A66),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'NIM: $studentId',
              style: TextStyle(color: Color(0xFF4A6583)),
            ),
            const SizedBox(height: 20),
            CourseSummary(totalCourses: courseList.length),
          ],
        ),
      ),
    );
  }
}
