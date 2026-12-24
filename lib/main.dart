import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'course_provider.dart';

const String studentName = 'Made Darma Krisaryawan';
const String studentId = '2415051081';

/*
==============================================================================
TAHAP 1 - IDENTIFIKASI LOCAL STATE vs SHARED STATE (Course Explorer)
==============================================================================
1. _isExpanded (status buka/tutup detail pada CourseCard)          -> Local State
2. currentIndex (tab navigasi aktif pada MainNavigationPage)       -> Local State
3. filter/visibilitas teks sementara di form lokal                 -> Local State
4. favoriteIds (daftar ID course yang ditandai favorit)            -> Shared State
5. courses (daftar data mata kuliah dari JSON / API)               -> Shared State
6. isLoading & error (status proses pengambilan data async)        -> Shared State

TAHAP 3 - LIFTING STATE UP & SINGLE SOURCE OF TRUTH
==============================================================================
- Single Source of Truth: `favoriteIds` hanya disimpan di `_MainNavigationPageState`
  (ancestor terdekat yang menaungi `HomeScreen` dan `CoursesScreen`).
- Child widget (`CourseCard` dan `CourseSummary`) TIDAK menyimpan salinan state
  favorite sendiri, melainkan menerima nilai melalui constructor (`isFavorite`,
  `favoriteCount`) dan mengirim aksi ke parent melalui callback (`onFavoriteChanged`).

TAHAP 4 - VALUENOTIFIER vs SETSTATE
==============================================================================
- `setState()` membangun ulang seluruh subtree method `build()` dari widget
  StatefulWidget pemiliknya, meskipun hanya satu angka kecil yang berubah.
- `ValueNotifier<int>` + `ValueListenableBuilder<int>` memungkinkan hanya widget
  di dalam `builder` yang dibangun ulang saat `.value` berubah, tanpa memanggil
  `setState()` pada parent.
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
  int currentIndex = 0;

  // SINGLE SOURCE OF TRUTH: satu-satunya tempat penyimpanan state favorite.
  final Set<String> favoriteIds = {'MOB01', 'MOB03'};

  // TAHAP 4: ValueNotifier<int> untuk memantau satu nilai sederhana
  // (jumlah favorite) tanpa memanggil setState() pada seluruh parent.
  late final ValueNotifier<int> favoriteCountNotifier =
      ValueNotifier<int>(favoriteIds.length);

  @override
  void dispose() {
    favoriteCountNotifier.dispose();
    super.dispose();
  }

  void toggleFavorite(String courseId) {
    setState(() {
      if (favoriteIds.contains(courseId)) {
        favoriteIds.remove(courseId);
      } else {
        favoriteIds.add(courseId);
      }
      favoriteCountNotifier.value = favoriteIds.length;
    });
  }

  void clearFavorites() {
    setState(() {
      favoriteIds.clear();
      favoriteCountNotifier.value = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        favoriteIds: favoriteIds,
        favoriteCountNotifier: favoriteCountNotifier,
        onFavoriteChanged: toggleFavorite,
        onClearFavorites: clearFavorites,
      ),
      CoursesScreen(
        favoriteIds: favoriteIds,
        favoriteCountNotifier: favoriteCountNotifier,
        onFavoriteChanged: toggleFavorite,
        onClearFavorites: clearFavorites,
      ),
      ProfileScreen(favoriteCountNotifier: favoriteCountNotifier),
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

// Widget ringkasan Courses & Favorites (sesuai tampilan worksheet)
// Kotak Favorites memakai ValueListenableBuilder agar hanya angkanya yang rebuild.
class CourseSummary extends StatelessWidget {
  final int totalCourses;
  final ValueNotifier<int> favoriteCountNotifier;
  final VoidCallback? onClearFavorites;

  const CourseSummary({
    super.key,
    required this.totalCourses,
    required this.favoriteCountNotifier,
    this.onClearFavorites,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryBox(label: 'Courses', value: '$totalCourses'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ValueListenableBuilder<int>(
            valueListenable: favoriteCountNotifier,
            builder: (context, count, child) {
              return _SummaryBox(
                label: 'Favorites',
                value: '$count',
                trailing: (count > 0 && onClearFavorites != null)
                    ? TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: onClearFavorites,
                        child: const Text(
                          'Reset',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : null,
              );
            },
          ),
        ),
      ],
    );
  }
}

// Eksperimen khusus Tahap 4: mengubah ValueNotifier.value TANPA memanggil setState().
class FavoriteCounterExperiment extends StatelessWidget {
  final ValueNotifier<int> counter;

  const FavoriteCounterExperiment({super.key, required this.counter});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD0E1F2)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.bolt_rounded,
            size: 20,
            color: Color(0xFF1565C0),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ValueListenableBuilder<int>(
              valueListenable: counter,
              builder: (context, value, child) {
                return Text(
                  'Counter Favorit (ValueNotifier): $value',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF143A66),
                  ),
                );
              },
            ),
          ),
          IconButton(
            tooltip: 'Kurangi',
            visualDensity: VisualDensity.compact,
            onPressed: () {
              if (counter.value > 0) counter.value--;
            },
            icon: const Icon(Icons.remove_circle_outline, size: 20),
            color: const Color(0xFF1565C0),
          ),
          IconButton(
            tooltip: 'Tambah',
            visualDensity: VisualDensity.compact,
            onPressed: () {
              counter.value++;
            },
            icon: const Icon(Icons.add_circle_outline, size: 20),
            color: const Color(0xFF1565C0),
          ),
        ],
      ),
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
  final Set<String> favoriteIds;
  final ValueNotifier<int> favoriteCountNotifier;
  final ValueChanged<String> onFavoriteChanged;
  final VoidCallback onClearFavorites;

  const HomeScreen({
    super.key,
    required this.favoriteIds,
    required this.favoriteCountNotifier,
    required this.onFavoriteChanged,
    required this.onClearFavorites,
  });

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
            favoriteCountNotifier: favoriteCountNotifier,
            onClearFavorites: onClearFavorites,
          ),
          const SizedBox(height: 12),
          FavoriteCounterExperiment(counter: favoriteCountNotifier),
          const SizedBox(height: 14),
          for (final course in previewCourses) ...[
            CourseCard(
              course: course,
              isFavorite: favoriteIds.contains(course.id),
              onFavoriteChanged: () => onFavoriteChanged(course.id),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

// CourseCard tidak menyimpan salinan state favorite (hanya menerima isFavorite & callback).
// Hanya `_isExpanded` yang menjadi local state karena murni urusan tampilan kartu ini.
class CourseCard extends StatefulWidget {
  final Course course;
  final bool isFavorite;
  final VoidCallback onFavoriteChanged;

  const CourseCard({
    super.key,
    required this.course,
    required this.isFavorite,
    required this.onFavoriteChanged,
  });

  @override
  State<CourseCard> createState() => _CourseCardState();
}

class _CourseCardState extends State<CourseCard> {
  bool _isExpanded = false; // LOCAL STATE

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
                  IconButton(
                    tooltip: widget.isFavorite
                        ? 'Hapus dari favorit'
                        : 'Tambah ke favorit',
                    onPressed: widget.onFavoriteChanged,
                    icon: Icon(
                      widget.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: widget.isFavorite
                          ? Colors.redAccent
                          : const Color(0xFF7B93AC),
                    ),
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
  final Set<String> favoriteIds;
  final ValueNotifier<int> favoriteCountNotifier;
  final ValueChanged<String> onFavoriteChanged;
  final VoidCallback onClearFavorites;

  const CoursesScreen({
    super.key,
    required this.favoriteIds,
    required this.favoriteCountNotifier,
    required this.onFavoriteChanged,
    required this.onClearFavorites,
  });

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
            favoriteCountNotifier: favoriteCountNotifier,
            onClearFavorites: onClearFavorites,
          ),
          const SizedBox(height: 16),
          for (final course in courseList) ...[
            CourseCard(
              course: course,
              isFavorite: favoriteIds.contains(course.id),
              onFavoriteChanged: () => onFavoriteChanged(course.id),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final ValueNotifier<int> favoriteCountNotifier;

  const ProfileScreen({super.key, required this.favoriteCountNotifier});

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
            CourseSummary(
              totalCourses: courseList.length,
              favoriteCountNotifier: favoriteCountNotifier,
            ),
          ],
        ),
      ),
    );
  }
}
