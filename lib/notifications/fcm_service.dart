import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  debugPrint('Pesan FCM diterima saat aplikasi di latar belakang.');
  debugPrint('ID pesan: ${message.messageId}');
}

class FcmService {
  static Future<void> init() async {
    final messaging = FirebaseMessaging.instance;

    // Mendaftarkan handler pesan latar belakang.
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Meminta izin notifikasi.
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('Izin notifikasi: ${settings.authorizationStatus}');

    // Menerima Firebase Installation ID.
    messaging.onRegistered.listen((installationId) {
      debugPrint('Firebase Installation ID: $installationId');
    });

    await messaging.register();

    // Menerima pesan saat aplikasi sedang dibuka.
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Pesan FCM diterima saat aplikasi terbuka.');
      debugPrint('Judul: ${message.notification?.title}');
      debugPrint('Isi: ${message.notification?.body}');
    });

    // Mendeteksi ketika pengguna menekan notifikasi.
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Pengguna membuka aplikasi melalui notifikasi.');
    });

    // Memeriksa pesan yang membuka aplikasi dari kondisi tertutup.
    final initialMessage = await messaging.getInitialMessage();

    if (initialMessage != null) {
      debugPrint('Aplikasi dibuka melalui notifikasi FCM.');
    }
  }
}
