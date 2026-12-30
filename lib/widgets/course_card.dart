import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../providers/course_provider.dart';

class CourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback? onTap;

  const CourseCard({
    super.key,
    required this.course,
    this.onTap,
  });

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
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFC5D8EC)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF143A66),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '${course.code} • ${course.credits} SKS',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF4A6583),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          course.status,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _statusColor(course.status),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Consumer<CourseProvider>(
                builder: (context, provider, child) {
                  final isFav = provider.isFavorite(course.code);
                  return IconButton(
                    tooltip: isFav
                        ? 'Hapus dari favorit'
                        : 'Tambah ke favorit',
                    onPressed: () {
                      context
                          .read<CourseProvider>()
                          .toggleFavorite(course.code);
                    },
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav
                          ? Colors.redAccent
                          : const Color(0xFF7B93AC),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
