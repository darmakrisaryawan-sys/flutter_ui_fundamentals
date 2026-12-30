import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/course.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Pertemuan 7 - Tahap 4 : Service Layer REST API (menggantikan CourseService)

class CourseApiService {
  final String baseUrl;

  CourseApiService(this.baseUrl);

  Future<List<Course>> getCourses() async {
    final response = await http.get(Uri.parse('$baseUrl/courses'));

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil course (HTTP ${response.statusCode})');
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((e) => Course.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
