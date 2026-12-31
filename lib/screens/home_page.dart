import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/profile_service.dart';
import '../widgets/async_course_list_section.dart';
import '../widgets/course_summary.dart';
import '../widgets/role_guard.dart';
import '../widgets/student_identity_banner.dart';
import 'course_form_page.dart';
import 'login_page.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Worksheet 9 - Praktik 8 : Request Notification Permission pada HomePage

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<UserProfile?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = ProfileService().getMyProfile();
    _setupNotification();
  }

  
  Future<void> _setupNotification() async {
    debugPrint('>>> Mulai setup notification...');
    final status = await NotificationService.instance.requestPermission();
    debugPrint('>>> Status permission: $status');
    await NotificationService.instance.initMessageListeners();
    final token = await NotificationService.instance.getToken();
    debugPrint('>>> Selesai getToken: $token');
    if (token != null) {
      // Hapus komentar jika sudah membuat tabel device_tokens
      // await NotificationService.instance.saveTokenToSupabase(token);
    }
  }


  void _reloadProfile() {
    setState(() {
      _profileFuture = ProfileService().getMyProfile();
    });
  }

  Future<void> _logout() async {
    await AuthService.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _buildUserInfoCard(UserProfile? profile) {
    final user = AuthService.instance.currentUser;
    final displayName = (profile != null && profile.name.isNotEmpty)
        ? profile.name
        : (user?.email ?? '-');
    final displayEmail = profile?.email ?? user?.email ?? '-';
    final displayRole = profile?.role ?? 'seeker';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC5D8EC)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: Color(0xFFEAF2FA),
            child: Icon(Icons.person, color: Color(0xFF1565C0)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF143A66),
                  ),
                ),
                Text(
                  displayEmail,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF607D8B),
                  ),
                ),
              ],
            ),
          ),
          Chip(
            avatar: const Icon(Icons.badge_outlined, size: 16),
            label: Text(
              displayRole,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: const Color(0xFFEAF2FA),
            side: BorderSide.none,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile?>(
      future: _profileFuture,
      builder: (context, snapshot) {
        final profile = snapshot.data;
        final userRole = profile?.role ?? 'seeker';

        return Scaffold(
          appBar: AppBar(
            title: Text('Course Data Manager ($userRole)'),
            actions: [
              IconButton(
                tooltip: 'Refresh Role & Profil',
                icon: const Icon(Icons.refresh),
                onPressed: _reloadProfile,
              ),
              IconButton(
                tooltip: 'Logout',
                icon: const Icon(Icons.logout),
                onPressed: _logout,
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const StudentIdentityBanner(),
              const SizedBox(height: 10),
              if (snapshot.connectionState == ConnectionState.waiting)
                const LinearProgressIndicator(minHeight: 2)
              else if (snapshot.hasError)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3F3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF2B8B5)),
                  ),
                  child: Text(
                    'Gagal memuat profil dari Supabase: ${snapshot.error}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF7F1D1D),
                    ),
                  ),
                )
              else ...[
                _buildUserInfoCard(profile),
                if (profile == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFFE082)),
                      ),
                      child: const Text(
                        'Data profil belum ditemukan di tabel public.profiles (atau terblokir RLS), sehingga role default "seeker" ditampilkan.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFFE65100),
                        ),
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 12),

              // Tombol "Tambah Course" hanya muncul untuk role owner & admin
              RoleGuard(
                role: userRole,
                allowed: const ['owner', 'admin'],
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: const Color(0xFFEAF7F3),
                        foregroundColor: const Color(0xFF00796B),
                        side: const BorderSide(color: Color(0xFFB2DFDB)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CourseFormPage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text(
                        'Tambah Course',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),

              // Menu tambahan khusus role admin
              if (userRole == 'admin')
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFE082)),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.admin_panel_settings,
                          color: Color(0xFFF57C00),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Mode Admin: Akses penuh manajemen Course Data Manager',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFE65100),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const CourseSummary(showReset: true),
              const SizedBox(height: 14),
              const AsyncCourseListSection(maxItems: 3),
            ],
          ),
        );
      },
    );
  }
}
