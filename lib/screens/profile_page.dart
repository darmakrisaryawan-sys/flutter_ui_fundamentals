import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../widgets/course_summary.dart';
import '../widgets/student_identity_banner.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            StudentIdentityBanner(),
            SizedBox(height: 24),
            CircleAvatar(
              radius: 40,
              backgroundColor: Color(0xFFEAF2FA),
              child: Icon(Icons.person, size: 44, color: Color(0xFF1565C0)),
            ),
            SizedBox(height: 12),
            Text(
              studentName,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF143A66),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'NIM: $studentId',
              style: TextStyle(color: Color(0xFF4A6583)),
            ),
            SizedBox(height: 20),
            CourseSummary(),
          ],
        ),
      ),
    );
  }
}
