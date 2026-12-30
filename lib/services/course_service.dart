import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/course.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Tahap 9   : Service / Data Source (membaca JSON asset)

class CourseService {
  static const String _assetPath = 'assets/data/student_data.json';

  Future<List<Course>> loadCourses() async {
    final jsonString = await rootBundle.loadString(_assetPath);
    final data = jsonDecode(jsonString) as Map<String, dynamic>;
    final list = data['courses'] as List<dynamic>;

    return list
        .map((e) => Course.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
