import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_keys.dart';

// Mahasiswa : Made Darma Krisaryawan
// NIM       : 2415051081
// Worksheet 9 - Praktik 8, 9 & 10 : Notification Service (Android & Web)

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedAppSub;
  bool _listenersInitialized = false;

  // Isi dengan VAPID Key dari Firebase Console (khusus Web)
  static const String _webVapidKey = 'ISI_VAPID_KEY_DARI_FIREBASE_CONSOLE';

  /// Meminta izin notifikasi dan mengembalikan statusnya
  Future<AuthorizationStatus> requestPermission() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      debugPrint(
        'Notification permission: ${settings.authorizationStatus.name}',
      );
      return settings.authorizationStatus;
    } catch (e) {
      debugPrint('Gagal meminta izin notifikasi: $e');
      return AuthorizationStatus.notDetermined;
    }
  }

  /// Mendapatkan FCM token (otomatis memakai vapidKey jika berjalan di Web)
  Future<String?> getToken() async {
    try {
      final token = await _messaging.getToken(
        vapidKey: kIsWeb ? _webVapidKey : null,
      );
      debugPrint('FCM Token: $token');
      return token;
    } catch (e) {
      debugPrint('Gagal mendapatkan FCM Token: $e');
      return null;
    }
  }

  /// Mendengarkan pembaruan token perangkat
  void listenTokenRefresh(void Function(String token) onRefresh) {
    _messaging.onTokenRefresh.listen((newToken) {
      debugPrint('FCM Token diperbarui: $newToken');
      onRefresh(newToken);
    });
  }

  /// Praktik 10: Menangani pesan saat foreground, background tap, & terminated
  Future<void> initMessageListeners() async {
    if (_listenersInitialized) return;
    _listenersInitialized = true;

    // 1. Foreground: tampilkan notifikasi dalam bentuk SnackBar
    _foregroundSub = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final title = message.notification?.title ?? 'Notifikasi Baru';
      final body = message.notification?.body ?? '';
      debugPrint('Foreground message: $title - $body');

      messengerKey.currentState?.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (body.isNotEmpty) Text(body),
            ],
          ),
        ),
      );
    });

    // 2. Background -> user mengetuk notifikasi untuk membuka aplikasi
    _openedAppSub =
        FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint(
        'Notifikasi dibuka dari background: ${message.notification?.title}',
      );
    });

    // 3. Terminated -> aplikasi dibuka langsung dari notifikasi
    try {
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        debugPrint(
          'Aplikasi dibuka dari terminated via notifikasi: ${initialMessage.notification?.title}',
        );
      }
    } catch (e) {
      debugPrint('Gagal memeriksa initialMessage: $e');
    }
  }

  /// Opsional: simpan FCM token ke tabel device_tokens di Supabase
  Future<void> saveTokenToSupabase(String token) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    await Supabase.instance.client.from('device_tokens').upsert({
      'token': token,
      'user_id': user.id,
      'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  void dispose() {
    _foregroundSub?.cancel();
    _openedAppSub?.cancel();
    _listenersInitialized = false;
  }
}
