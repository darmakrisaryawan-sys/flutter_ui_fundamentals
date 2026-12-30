import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';
import 'course_form_page.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Pertemuan 7 - Tahap 8 : Detail Course + Edit & Delete

class CourseDetailPage extends StatelessWidget {
  final Course course;

  const CourseDetailPage({super.key, required this.course});

  Future<void> _confirmAndDelete(
    BuildContext context,
    Course currentCourse,
  ) async {
    if (currentCourse.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID course tidak ditemukan')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Course'),
          content: Text(
            'Yakin ingin menghapus "${currentCourse.title}" (${currentCourse.code})?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    final provider = context.read<CourseProvider>();
    final success = await provider.deleteCourse(
      currentCourse.id!,
      code: currentCourse.code,
    );

    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Course "${currentCourse.code}" berhasil dihapus'),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Gagal menghapus course'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    final currentCourse = provider.courses.firstWhere(
      (c) => c.code == course.code,
      orElse: () => course,
    );
    final isFav = provider.isFavorite(currentCourse.code);
    final isSaving = provider.isSaving;

    return Scaffold(
      appBar: AppBar(
        title: Text(currentCourse.code),
        actions: [
          IconButton(
            tooltip: 'Edit Course',
            icon: const Icon(Icons.edit),
            onPressed: isSaving
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CourseFormPage(course: currentCourse),
                      ),
                    );
                  },
          ),
          IconButton(
            tooltip: 'Hapus Course',
            icon: const Icon(Icons.delete_outline),
            onPressed: isSaving
                ? null
                : () => _confirmAndDelete(context, currentCourse),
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
                            onPressed: isSaving
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CourseFormPage(
                                          course: currentCourse,
                                        ),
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
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                        onPressed: isSaving
                            ? null
                            : () => _confirmAndDelete(context, currentCourse),
                        icon: isSaving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.delete_outline),
                        label: Text(
                          isSaving ? 'Menghapus...' : 'Hapus Course',
                        ),
                      ),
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
