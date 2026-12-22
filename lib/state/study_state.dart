import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/catatan.dart';
import '../models/jadwal.dart';
import '../models/tugas.dart'; // TAMBAHAN
import '../notifications/notifikasi_service.dart'; // TAMBAHAN NOTIFIKASI
import '../storage/database_helper.dart';

class StudyState extends ChangeNotifier {
  final _db = DatabaseHelper();
  List<Catatan> _catatan = [];
  List<Jadwal> _jadwal = [];
  List<Tugas> _tugas = []; // TAMBAHAN

  List<Catatan> get catatan => List.unmodifiable(_catatan);
  List<Jadwal> get jadwal => List.unmodifiable(_jadwal);
  List<Tugas> get tugas => List.unmodifiable(_tugas); // TAMBAHAN

  String? _filter;
  String? get filterMatkul => _filter;

  /// Mata kuliah terakhir yang dipilih, disimpan di shared_preferences.
  Future<void> pilihFilter(String? matkul) async {
    _filter = matkul;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (matkul == null) {
      await prefs.remove('matkul_terakhir');
    } else {
      await prefs.setString('matkul_terakhir', matkul);
    }
  }

  Future<void> muat() async {
    final prefs = await SharedPreferences.getInstance();
    _filter = prefs.getString('matkul_terakhir');
    _catatan = (await _db.semua('catatan')).map(Catatan.fromMap).toList();
    _jadwal = (await _db.semua('jadwal')).map(Jadwal.fromMap).toList();
    const hari = [
      'senin',
      'selasa',
      'rabu',
      'kamis',
      'jumat',
      'sabtu',
      'minggu',
    ];
    int urutan(Jadwal j) => hari.indexOf(j.hari.toLowerCase());
    _jadwal.sort(
      (a, b) => urutan(a) != urutan(b)
          ? urutan(a).compareTo(urutan(b))
          : a.jam.compareTo(b.jam),
    );
    // TAMBAHAN
    _tugas = (await _db.semua('tugas')).map(Tugas.fromMap).toList()
      ..sort((a, b) => a.tenggat.compareTo(b.tenggat));
    notifyListeners();
  }

  Future<void> simpanCatatan(Catatan c) async {
    await _db.simpan('catatan', c.toMap());
    await muat();
  }

  Future<void> simpanJadwal(Jadwal j) async {
    await _db.simpan('jadwal', j.toMap());
    await muat();
  }

  // TAMBAHAN
  Future<void> simpanTugas(Tugas t) async {
    await _db.simpan('tugas', t.toMap());
    await muat();
    await NotifikasiService.jadwalkan(_tugas); // TAMBAHAN NOTIFIKASI
  }

  Future<void> hapus(String tabel, int id) async {
    await _db.hapus(tabel, id);
    await muat();
    // TAMBAHAN NOTIFIKASI
    if (tabel == 'tugas') await NotifikasiService.jadwalkan(_tugas);
  }
}
