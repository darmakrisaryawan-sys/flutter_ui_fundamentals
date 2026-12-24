import 'package:material_ui/material_ui.dart';

const String studentName = 'Made Darma Krisaryawan';
const String studentId = '2415051081';

/*
==============================================================================
TAHAP 1 - IDENTIFIKASI LOCAL STATE vs SHARED STATE (Course Explorer)
==============================================================================
1. _isExpanded (status buka/tutup detail pada CourseCardWithLocalState)
   - Jenis  : Local State
   - Alasan : Hanya memengaruhi tampilan satu kartu course tertentu dan tidak
              dibutuhkan oleh screen atau widget lain.

2. currentIndex (tab navigasi aktif pada MainNavigationPage)
   - Jenis  : Local State
   - Alasan : Hanya dipakai oleh NavigationBar pada MainNavigationPage untuk
              menentukan halaman mana yang sedang ditampilkan.

3. searchQuery / filter lokal di satu form (mis. visibilitas teks/filter sementara)
   - Jenis  : Local State
   - Alasan : Bersifat sementara (ephemeral) dan hanya relevan pada widget input
              atau halaman tempat kontrol tersebut berada.

4. favoriteIds (daftar ID course yang ditandai favorit)
   - Jenis  : Shared State
   - Alasan : Dibutuhkan lintas widget dan screen (CourseCard, CoursesScreen,
              halaman Detail, dan nantinya FavoritesPage) agar selalu sinkron.

5. courses (daftar data mata kuliah dari JSON / API)
   - Jenis  : Shared State
   - Alasan : Menjadi sumber data utama yang ditampilkan di berbagai bagian
              aplikasi (ringkasan Home, daftar Courses, detail, dan Favorites).

6. isLoading & error (status proses pengambilan data async)
   - Jenis  : Shared State
   - Alasan : Memengaruhi tampilan UI di level halaman saat memuat data course
              (menampilkan loading indicator, pesan error, atau daftar data).
==============================================================================
*/

void main() {
  runApp(const CourseExplorerApp());
}

class CourseExplorerApp extends StatelessWidget {
  const CourseExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Course Explorer',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const MainNavigationPage(),
    );
  }
}

class Course {
  final String id;
  final String title;
  final String category;
  final String description;
  final IconData icon;

  const Course({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.icon,
  });
}

const List<Course> courseList = [
  Course(
    id: 'IF101',
    title: 'Flutter UI Fundamentals',
    category: 'Mobile Development',
    description: 'Mempelajari widget Flutter, layout responsif, navigasi, dan interaksi pengguna.',
    icon: Icons.phone_android,
  ),
  Course(
    id: 'IF102',
    title: 'Dart Programming',
    category: 'Programming',
    description: 'Mempelajari variabel, fungsi, class, collection, dan dasar pemrograman Dart.',
    icon: Icons.code,
  ),
  Course(
    id: 'IF103',
    title: 'Responsive Design',
    category: 'UI/UX',
    description: 'Mempelajari desain antarmuka yang menyesuaikan ukuran layar ponsel, tablet, dan desktop.',
    icon: Icons.devices,
  ),
  Course(
    id: 'IF104',
    title: 'Database Fundamentals',
    category: 'Database',
    description: 'Mempelajari dasar basis data, tabel, relasi, dan pengelolaan informasi.',
    icon: Icons.storage,
  ),
];

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int currentIndex = 0;
  // TAHAP 2: Shared state 'favoriteIds' disimpan di parent (MainNavigationPage).
  final Set<String> favoriteIds = {};

  void toggleFavorite(Course course) {
    setState(() {
      if (favoriteIds.contains(course.id)) {
        favoriteIds.remove(course.id);
      } else {
        favoriteIds.add(course.id);
      }
    });
  }

  void clearFavorites() {
    setState(() {
      favoriteIds.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    // PROP DRILLING: favoriteIds & callback harus diteruskan berulang kali
    // melalui constructor ke beberapa widget child yang berbeda.
    final pages = [
      // Child 1: HomeScreen (meneruskan lagi ke CourseSummary)
      HomeScreen(
        favoriteIds: favoriteIds,
        onClearFavorites: clearFavorites,
      ),
      // Child 2: CoursesScreen (meneruskan lagi ke CourseSummary & CourseCardWithLocalState)
      CoursesScreen(
        favoriteIds: favoriteIds,
        onToggleFavorite: toggleFavorite,
        onClearFavorites: clearFavorites,
      ),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => setState(() => currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'Courses',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// Child 1 yang menerima state favoriteIds & callback dari parent (prop drilling)
class HomeScreen extends StatelessWidget {
  final Set<String> favoriteIds;
  final VoidCallback onClearFavorites;

  const HomeScreen({
    super.key,
    required this.favoriteIds,
    required this.onClearFavorites,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Course Explorer')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Selamat Datang!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(studentName),
            Text('NIM: $studentId'),
            const SizedBox(height: 16),
            // Meneruskan ulang props yang sama ke CourseSummary
            CourseSummary(
              totalCourses: courseList.length,
              favoriteCount: favoriteIds.length,
              onClearFavorites: onClearFavorites,
            ),
          ],
        ),
      ),
    );
  }
}

// Widget ringkasan yang membutuhkan jumlah favorite & aksi reset via constructor
class CourseSummary extends StatelessWidget {
  final int totalCourses;
  final int favoriteCount;
  final VoidCallback onClearFavorites;

  const CourseSummary({
    super.key,
    required this.totalCourses,
    required this.favoriteCount,
    required this.onClearFavorites,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Total Courses: $totalCourses  •  Favorites: $favoriteCount',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (favoriteCount > 0)
              TextButton(
                onPressed: onClearFavorites,
                child: const Text('Reset'),
              ),
          ],
        ),
      ),
    );
  }
}

// Widget dengan Local State (Expand/Collapse Deskripsi Course)
class CourseCardWithLocalState extends StatefulWidget {
  final Course course;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const CourseCardWithLocalState({
    super.key,
    required this.course,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<CourseCardWithLocalState> createState() =>
      _CourseCardWithLocalStateState();
}

class _CourseCardWithLocalStateState extends State<CourseCardWithLocalState> {
  bool _isExpanded = false; // LOCAL STATE

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded; // Mengubah local state
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(widget.course.icon),
                  const Spacer(),
                  IconButton(
                    onPressed: widget.onToggleFavorite,
                    icon: Icon(
                      widget.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: widget.isFavorite ? Colors.red : null,
                    ),
                  ),
                ],
              ),
              Text(
                widget.course.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(widget.course.category),
              if (_isExpanded) ...[
                const SizedBox(height: 8),
                Text(
                  widget.course.description,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
              const SizedBox(height: 4),
              Text(
                _isExpanded ? 'Tutup detail' : 'Ketuk untuk lihat detail',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Child 2: CoursesScreen menjadi perantara (prop drilling) bagi CourseSummary & CourseCardWithLocalState.
// Masalah: CoursesScreen sendiri tidak mengubah favoriteIds, tetapi tetap harus
// menerima dan meneruskan favoriteIds, onToggleFavorite, serta onClearFavorites.
class CoursesScreen extends StatelessWidget {
  final Set<String> favoriteIds;
  final ValueChanged<Course> onToggleFavorite;
  final VoidCallback onClearFavorites;

  const CoursesScreen({
    super.key,
    required this.favoriteIds,
    required this.onToggleFavorite,
    required this.onClearFavorites,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Courses')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Pembuat: $studentName | NIM: $studentId',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 10),
          // Meneruskan lagi favoriteCount & callback ke CourseSummary
          CourseSummary(
            totalCourses: courseList.length,
            favoriteCount: favoriteIds.length,
            onClearFavorites: onClearFavorites,
          ),
          const SizedBox(height: 10),
          for (final course in courseList)
            // Meneruskan lagi isFavorite & callback ke CourseCardWithLocalState
            CourseCardWithLocalState(
              course: course,
              isFavorite: favoriteIds.contains(course.id),
              onToggleFavorite: () => onToggleFavorite(course),
            ),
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
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person, size: 64),
            Text(
              studentName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text('NIM: $studentId'),
          ],
        ),
      ),
    );
  }
}
