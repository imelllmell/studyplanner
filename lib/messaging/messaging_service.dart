
// ignore_for_file: deprecated_member_use
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

Future<void> setupMessaging({
  required void Function(RemoteMessage message) onForegroundMessage,
}) async {
  try {
    final messaging = FirebaseMessaging.instance;

    // Meminta izin notifikasi
    final settings = await messaging.requestPermission();

    debugPrint(
      'Status izin notifikasi: ${settings.authorizationStatus}',
    );

    // Menerima notifikasi ketika aplikasi terbuka
    FirebaseMessaging.onMessage.listen(onForegroundMessage);

    // Mengambil dan menyimpan token perangkat
    await getDeviceToken();

    // Memperbarui token jika Firebase menggantinya
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      await saveTokenToFirestore(newToken);
    });

  } catch (e) {
    debugPrint('Setup messaging gagal: $e');
  }
}

Future<String?> getDeviceToken() async {
  try {
    final token = await FirebaseMessaging.instance.getToken();

    debugPrint('FCM TOKEN HP INI: $token');

    if (token != null) {
      await saveTokenToFirestore(token);
    }

    return token;
  } catch (e) {
    debugPrint('Gagal mengambil token: $e');
    return null;
  }
}

Future<void> saveTokenToFirestore(String token) async {
  try {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      debugPrint('Pengguna belum login. Token belum disimpan.');
      return;
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
      'fcmToken': token,
    }, SetOptions(merge: true));

    debugPrint('FCM Token berhasil disimpan.');
    debugPrint('UID pengguna: ${user.uid}');

  } catch (e) {
    debugPrint('Gagal menyimpan FCM Token: $e');
  }
}
