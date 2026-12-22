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
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _siap = true;
  }

  static Future<void> jadwalkan(List<Tugas> daftar) async {
    try {
      await _init();
      await _plugin.cancelAll();

      final sekarang = DateTime.now();

      for (final t in daftar) {
        if (t.selesai || t.id == null ||
            !t.tenggat.isAfter(sekarang)) {
          continue;
        }

        final dasar = (t.id!.abs() % 1000000000) * 2;

        final pengingat = [
          (
            id: dasar,
            waktu: t.tenggat.subtract(
              const Duration(days: 1),
            ),
            pesan: 'Deadline tugas besok: ${t.judul}',
          ),
          (
            id: dasar + 1,
            waktu: t.tenggat.subtract(
              const Duration(minutes: 20),
            ),
            pesan: 'Deadline tugas tinggal 20 menit: ${t.judul}',
          ),
        ];

        for (final p in pengingat) {
          if (!p.waktu.isAfter(sekarang)) continue;

          await _plugin.zonedSchedule(
            p.id,
            'Pengingat StudyPlanner',
            p.pesan,
            tz.TZDateTime.from(p.waktu, tz.local),
            _detail,
            androidScheduleMode:
                AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }

      final antre =
          await _plugin.pendingNotificationRequests();

      debugPrint(
        '[StudyPlanner] Pengingat antre: ${antre.length}',
      );
    } catch (e) {
      debugPrint(
        '[StudyPlanner] Gagal menjadwalkan notifikasi: $e',
      );
    }
  }
}
