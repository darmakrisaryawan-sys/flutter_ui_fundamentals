import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../repositories/course_repository.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Tahap 12  : Dipindahkan ke lib/providers/course_provider.dart

class CourseProvider extends ChangeNotifier {
  final CourseRepository repository;

  CourseProvider(this.repository);

  List<Course> courses = [];
  bool isLoading = false;
  String? error;

  final Set<String> favorites = {'MOB01', 'MOB03'};

  Future<void> loadCourses() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      courses = await repository.getCourses();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<Course> get favoriteCourses =>
      courses.where((course) => favorites.contains(course.code)).toList();

  bool isFavorite(String code) => favorites.contains(code);

  int get favoriteCount => favorites.length;

  void toggleFavorite(String code) {
    if (favorites.contains(code)) {
      favorites.remove(code);
    } else {
      favorites.add(code);
    }
    notifyListeners();
  }

  void clearFavorites() {
    favorites.clear();
    notifyListeners();
  }
}
