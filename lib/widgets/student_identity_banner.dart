import 'package:material_ui/material_ui.dart';

import '../constants.dart';

class StudentIdentityBanner extends StatelessWidget {
  const StudentIdentityBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD0E1F2)),
      ),
      child: const Text(
        '$studentId • $studentName',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: Color(0xFF143A66),
        ),
      ),
    );
  }
}
