import '../models/course.dart';
import '../services/course_api_service.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Pertemuan 7 - Tahap 8 : Repository Layer

class CourseRepository {
  final CourseApiService apiService;

  CourseRepository(this.apiService);

  Future<List<Course>> getCourses() => apiService.getCourses();

  Future<Course> createCourse(Course course) =>
      apiService.createCourse(course);

  Future<void> updateCourse(int id, Course course) =>
      apiService.updateCourse(id, course);

  Future<void> deleteCourse(int id) => apiService.deleteCourse(id);
}
