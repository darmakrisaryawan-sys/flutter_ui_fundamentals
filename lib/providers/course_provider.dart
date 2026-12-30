import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../repositories/course_repository.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Pertemuan 7 - Tahap 8 : State Management (CourseProvider)

class CourseProvider extends ChangeNotifier {
  final CourseRepository repository;

  CourseProvider(this.repository);

  List<Course> courses = [];
  final Set<String> _favoriteCodes = {};
  bool isLoading = false;
  bool isSaving = false;
  String? error;

  Set<String> get favoriteCodes => _favoriteCodes;

  int get favoriteCount => _favoriteCodes.length;

  List<Course> get favoriteCourses =>
      courses.where((c) => _favoriteCodes.contains(c.code)).toList();

  bool isFavorite(String code) => _favoriteCodes.contains(code);

  void toggleFavorite(String code) {
    if (_favoriteCodes.contains(code)) {
      _favoriteCodes.remove(code);
    } else {
      _favoriteCodes.add(code);
    }
    notifyListeners();
  }

  void clearFavorites() {
    _favoriteCodes.clear();
    notifyListeners();
  }

  void resetFavorites() => clearFavorites();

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

  Future<bool> createCourse(Course course) async {
    isSaving = true;
    error = null;
    notifyListeners();

    try {
      await repository.createCourse(course);
      await loadCourses();
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updateCourse(int id, Course course) async {
    isSaving = true;
    error = null;
    notifyListeners();

    try {
      await repository.updateCourse(id, course);
      await loadCourses();
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteCourse(int id, {String? code}) async {
    isSaving = true;
    error = null;
    notifyListeners();

    try {
      await repository.deleteCourse(id);
      // Hapus juga dari favorites agar tidak tersisa data yatim
      if (code != null) {
        _favoriteCodes.remove(code);
      }
      await loadCourses();
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}
