import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'models/course.dart';
import 'providers/course_provider.dart';
import 'repositories/course_repository.dart';
import 'screens/courses_page.dart';
import 'screens/favorites_page.dart';
import 'screens/home_page.dart';
import 'services/course_service.dart';

export 'constants.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Pertemuan 7 - Tahap 2 : HTTP GET dari Flutter (sementara sebelum dipindah ke service di Tahap 4)

const String apiBaseUrl = 'https://course-api-pearl.vercel.app';
const String apiUrl = '$apiBaseUrl/courses';

Future<List<Course>> fetchCourses() async {
  final response = await http.get(Uri.parse(apiUrl));

  if (response.statusCode == 200) {
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((e) => Course.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  throw Exception('HTTP ${response.statusCode}: ${response.body}');
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Uji sementara HTTP GET + parsing ke model Course
  fetchCourses().then((courses) {
    debugPrint('GET $apiUrl berhasil: ${courses.length} courses');
    for (final c in courses.take(3)) {
      debugPrint(' - ${c.code} | ${c.title} (${c.credits} SKS) [${c.status}]');
    }
  }).catchError((Object error) {
    debugPrint('GET $apiUrl gagal: $error');
  });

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
      title: 'Course Explorer v2',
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
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    const pages = [
      HomePage(),
      CoursesPage(),
      FavoritesPage(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  backgroundColor: const Color(0xFFEAF2FA),
                  indicatorColor: const Color(0xFF1565C0).withValues(alpha: 0.14),
                  selectedIndex: currentIndex,
                  onDestinationSelected: (index) =>
                      setState(() => currentIndex = index),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home, color: Color(0xFF1565C0)),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon:
                          Icon(Icons.menu_book, color: Color(0xFF1565C0)),
                      label: Text('Courses'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.favorite_outline),
                      selectedIcon:
                          Icon(Icons.favorite, color: Color(0xFF1565C0)),
                      label: Text('Favorites'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1, color: Color(0xFFD6E4F0)),
                Expanded(child: pages[currentIndex]),
              ],
            ),
          );
        }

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
              onDestinationSelected: (index) =>
                  setState(() => currentIndex = index),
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
                  icon: Icon(Icons.favorite_outline),
                  selectedIcon: Icon(Icons.favorite, color: Color(0xFF1565C0)),
                  label: 'Favorites',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
