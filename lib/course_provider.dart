import 'package:flutter/foundation.dart';

import 'models/course.dart';
import 'repositories/course_repository.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Tahap 5 & 10 : ChangeNotifier terhubung ke CourseRepository

class CourseProvider extends ChangeNotifier {
  final CourseRepository repository;

  CourseProvider(this.repository);

  final Set<String> favorites = {'MOB01', 'MOB03'};

  Future<List<Course>> fetchCoursesFromRepository() {
    return repository.getCourses();
  }

  bool isFavorite(String id) => favorites.contains(id);

  int get favoriteCount => favorites.length;

  void toggleFavorite(String id) {
    if (favorites.contains(id)) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }
    notifyListeners();
  }

  void clearFavorites() {
    favorites.clear();
    notifyListeners();
  }
}
