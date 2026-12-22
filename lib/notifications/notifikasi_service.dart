import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/tugas.dart';

class NotifikasiService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _siap = false;

  static const _detail = NotificationDetails(
    android: AndroidNotificationDetails(
      'tenggat_tugas',
      'Pengingat tenggat tugas',
      channelDescription: 'Pengingat tugas yang mendekati tenggat',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  static Future<void> _init() async {
    if (_siap) return;

    tzdata.initializeTimeZones();

    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    _siap = true;
  }

  /// Menjadwalkan ulang pengingat semua tugas yang belum selesai.
  static Future<void> jadwalkan(List<Tugas> daftar) async {
    try {
      await _init();
      await _plugin.cancelAll();
      final sekarang = DateTime.now();

      for (final t in daftar) {
        if (t.selesai || t.id == null || !t.tenggat.isAfter(sekarang)) {
          continue;
        }

        // Pengingat normal: satu jam sebelum tenggat.
        var waktu = t.tenggat.subtract(const Duration(hours: 1));

        // Jika tenggat kurang dari satu jam,
        // kirim pengingat satu menit setelah penjadwalan.
        if (!waktu.isAfter(sekarang)) {
          final sisa = t.tenggat.difference(sekarang);

          waktu = sekarang.add(
            sisa < const Duration(minutes: 1)
                ? sisa
                : const Duration(minutes: 1),
          );
        }

        final tunda = waktu.difference(sekarang);

        await _plugin.zonedSchedule(
       t.id!.remainder(2147483647),
          'Pengingat tugas',
          t.judul,
          tz.TZDateTime.now(tz.local).add(tunda),
          _detail,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }

      // TES SEMENTARA: hitung pengingat yang menunggu.
      final antre = await _plugin.pendingNotificationRequests();
      debugPrint('[StudyPlanner] Pengingat antre: ${antre.length}');
    } catch (e) {
      debugPrint('[StudyPlanner] Gagal menjadwalkan notifikasi: $e');
    }
  }
}