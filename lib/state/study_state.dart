import 'package:flutter/foundation.dart';
import '../models/catatan.dart';
import '../models/jadwal.dart';
import '../storage/database_helper.dart';

class StudyState extends ChangeNotifier {
  final _db = DatabaseHelper();
  List<Catatan> _catatan = [];
  List<Jadwal> _jadwal = [];

  List<Catatan> get catatan => List.unmodifiable(_catatan);
  List<Jadwal> get jadwal => List.unmodifiable(_jadwal);

  Future<void> muat() async {
    _catatan = (await _db.semua('catatan')).map(Catatan.fromMap).toList();
    _jadwal = (await _db.semua('jadwal')).map(Jadwal.fromMap).toList();
    const hari = ['senin', 'selasa', 'rabu', 'kamis', 'jumat', 'sabtu', 'minggu'];
    int urutan(Jadwal j) => hari.indexOf(j.hari.toLowerCase());
    _jadwal.sort((a, b) => urutan(a) != urutan(b)
        ? urutan(a).compareTo(urutan(b))
        : a.jam.compareTo(b.jam));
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

  Future<void> hapus(String tabel, int id) async {
    await _db.hapus(tabel, id);
    await muat();
  }
}
