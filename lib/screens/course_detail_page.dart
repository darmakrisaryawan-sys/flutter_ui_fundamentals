import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../providers/course_provider.dart';
import '../widgets/student_identity_banner.dart';

class CourseDetailPage extends StatelessWidget {
  final Course course;

  const CourseDetailPage({super.key, required this.course});

  Color _statusColor(String status) {
    switch (status) {
      case 'done':
        return const Color(0xFF00796B);
      case 'active':
        return const Color(0xFF1565C0);
      default:
        return const Color(0xFF607D8B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<CourseProvider>().isFavorite(course.code);

    return Scaffold(
      appBar: AppBar(
        title: Text(course.code),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
            onPressed: () {
              context.read<CourseProvider>().toggleFavorite(course.code);
            },
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.redAccent.shade100 : Colors.white,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const StudentIdentityBanner(),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFC5D8EC)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        course.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF143A66),
                        ),
                      ),
                    ),
                    Chip(
                      avatar: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        size: 16,
                        color: isFavorite
                            ? Colors.redAccent
                            : const Color(0xFF607D8B),
                      ),
                      label: Text(isFavorite ? 'Favorit' : 'Biasa'),
                      backgroundColor: const Color(0xFFEAF2FA),
                      side: BorderSide.none,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Kode: ${course.code}',
                  style: const TextStyle(color: Color(0xFF4A6583)),
                ),
                const SizedBox(height: 4),
                Text(
                  'SKS: ${course.credits}',
                  style: const TextStyle(color: Color(0xFF4A6583)),
                ),
                const SizedBox(height: 4),
                Text(
                  'Status: ${course.status}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _statusColor(course.status),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      context.read<CourseProvider>().toggleFavorite(course.code);
                    },
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                    ),
                    label: Text(
                      isFavorite
                          ? 'Hapus dari Favorit'
                          : 'Tambah ke Favorit',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
