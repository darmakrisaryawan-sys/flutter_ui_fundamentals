import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/course.dart';
import 'course_data_source.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Worksheet 9 - Praktik 5 : CRUD Supabase dengan ownership (owner_id) & RLS

class CourseSupabaseService implements CourseDataSource {
  final SupabaseClient supabase = Supabase.instance.client;

  String? get _uid => supabase.auth.currentUser?.id;

  @override
  Future<List<Course>> getCourses() async {
    final data = await supabase
        .from('courses')
        .select()
        .order('id');

    return (data as List<dynamic>)
        .map((e) => Course.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Course> createCourse(Course course) async {
    final uid = _uid;
    if (uid == null) {
      throw Exception('Pengguna belum login.');
    }

    final payload = {
      ...course.toJson(),
      'owner_id': uid,
    };

    final row = await supabase
        .from('courses')
        .insert(payload)
        .select()
        .single();

    return Course.fromJson(row);
  }

  @override
  Future<void> updateCourse(int id, Course course) async {
    final rows = await supabase
        .from('courses')
        .update(course.toJson())
        .eq('id', id)
        .select();

    if ((rows as List).isEmpty) {
      throw Exception(
        'Akses ditolak (RLS) atau course tidak ditemukan.',
      );
    }
  }

  @override
  Future<void> deleteCourse(int id) async {
    final rows = await supabase
        .from('courses')
        .delete()
        .eq('id', id)
        .select();

    if ((rows as List).isEmpty) {
      throw Exception(
        'Akses ditolak (RLS) atau course tidak ditemukan.',
      );
    }
  }
}
