import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';
import 'course_form_page.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Pertemuan 7 - Tahap 7 : Detail Course + Tombol Edit

class CourseDetailPage extends StatelessWidget {
  final Course course;

  const CourseDetailPage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    // Ambil data terbaru dari provider berdasarkan code (fallback ke data awal)
    final currentCourse = provider.courses.firstWhere(
      (c) => c.code == course.code,
      orElse: () => course,
    );
    final isFav = provider.isFavorite(currentCourse.code);

    return Scaffold(
      appBar: AppBar(
        title: Text(currentCourse.code),
        actions: [
          IconButton(
            tooltip: 'Edit Course',
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CourseFormPage(course: currentCourse),
                ),
              );
            },
          ),
          IconButton(
            tooltip: isFav ? 'Hapus dari Favorit' : 'Tambah ke Favorit',
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.redAccent : null,
            ),
            onPressed: () => provider.toggleFavorite(currentCourse.code),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                '$studentId • $studentName',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentCourse.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Kode: ${currentCourse.code}'),
                    Text('SKS: ${currentCourse.credits}'),
                    Text(
                      'Status: ${currentCourse.status}',
                      style: TextStyle(
                        color: currentCourse.status == 'done'
                            ? Colors.green
                            : (currentCourse.status == 'active'
                                ? Colors.blue
                                : Colors.orange),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      CourseFormPage(course: currentCourse),
                                ),
                              );
                            },
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit Course'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                provider.toggleFavorite(currentCourse.code),
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                            ),
                            label: Text(isFav ? 'Hapus Favorit' : 'Favoritkan'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
