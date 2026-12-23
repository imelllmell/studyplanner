import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/catatan.dart';
import '../models/jadwal.dart';
import '../models/tugas.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../notifications/notifikasi_service.dart';
import '../storage/database_helper.dart';

class StudyState extends ChangeNotifier {
  StudyState({
    AuthService? auth,
    FirestoreService? store,
    bool pantauAkun = true,
  }) : _store = pantauAkun ? (store ?? FirestoreService()) : null {
    if (pantauAkun) {
      final authService = auth ?? AuthService();
      _authSub = authService.authChanges.listen(_gantiUser);
    }
  }

  final FirestoreService? _store;
  final DatabaseHelper _db = DatabaseHelper.instance;
  final Set<String> _dariCloud = {};
  StreamSubscription<AuthUser?>? _authSub;
  final List<StreamSubscription<dynamic>> _subs = [];
  String? _uid;

  List<Catatan> _catatan = [];
  List<Jadwal> _jadwal = [];
  List<Tugas> _tugas = [];

  List<Catatan> get catatan => List.unmodifiable(_catatan);
  List<Jadwal> get jadwal => List.unmodifiable(_jadwal);
  List<Tugas> get tugas => List.unmodifiable(_tugas);

  String? _hari;
  String? get hariFilter => _hari;

  void pilihHari(String? hari) {
    _hari = hari;
    notifyListeners();
  }

  List<Jadwal> get jadwalTampil => _jadwal
      .where((j) => _hari == null || j.hari.toLowerCase() == _hari)
      .toList();

  String _kata = '';
  String? _filter;

  String? get filterMatkul =>
      _catatan.any((c) => c.mataKuliah == _filter) ? _filter : null;

  void cari(String kata) {
    _kata = kata;
    notifyListeners();
  }

  List<Catatan> get catatanTampil {
    final k = _kata.toLowerCase();
    final matkul = filterMatkul;
    final cocok = _catatan.where((c) =>
        (matkul == null || c.mataKuliah == matkul) &&
        (k.isEmpty ||
            c.judul.toLowerCase().contains(k) ||
            c.isi.toLowerCase().contains(k)));
    return [
      ...cocok.where((c) => c.penting),
      ...cocok.where((c) => !c.penting),
    ];
  }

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
    notifyListeners();
  }

  void _gantiUser(AuthUser? user) {
    if (user?.uid == _uid) return;
    _uid = user?.uid;
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _catatan = [];
    _jadwal = [];
    _tugas = [];
    _dariCloud.clear();
    notifyListeners();

    final uid = _uid;
    if (uid == null) return;

    unawaited(_muatLokal(uid));

    _pantau(uid, 'catatan', (data) {
      _catatan = data.map(Catatan.fromMap).toList();
    });

    _pantau(uid, 'jadwal', (data) {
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
      _jadwal = data.map(Jadwal.fromMap).toList()
        ..sort((a, b) => urutan(a) != urutan(b)
            ? urutan(a).compareTo(urutan(b))
            : a.jam.compareTo(b.jam));
    });

_pantau(uid, 'tugas', (data) {
      _tugas = data.map(Tugas.fromMap).toList()
        ..sort((a, b) => a.tenggat.compareTo(b.tenggat));

      unawaited(NotifikasiService.jadwalkan(_tugas));
    });
  }

  void _pantau(
    String uid,
    String koleksi,
    void Function(List<Map<String, dynamic>>) isi,
  ) {
    final store = _store;
    if (store == null) return;
    _subs.add(store.pantau(uid, koleksi).listen((data) {
      _dariCloud.add(koleksi);
      isi(data);
      notifyListeners();
      unawaited(_simpanLokal(uid, koleksi));
    }, onError: (Object e) => debugPrint('FIRESTORE ERROR: $e')));
  }

  /// Tampilkan salinan SQLite lebih dulu selama data cloud belum datang.
  Future<void> _muatLokal(String uid) async {
    try {
      final jadwal = await _db.ambilData('jadwal', uid);
      final tugas = await _db.ambilData('tugas', uid);
      if (_uid != uid) return;
      if (!_dariCloud.contains('jadwal')) {
        _jadwal = jadwal.map(Jadwal.fromMap).toList();
      }
      if (!_dariCloud.contains('tugas')) {
        _tugas = tugas.map(Tugas.fromMap).toList()
          ..sort((a, b) => a.tenggat.compareTo(b.tenggat));
      }
      notifyListeners();
    } catch (e) {
      debugPrint('SQLITE ERROR: $e');
    }
  }

  Future<void> _simpanLokal(String uid, String koleksi) async {
    try {
      if (koleksi == 'jadwal') {
        await _db.gantiData(
            koleksi, uid, _jadwal.map((j) => j.toMap()).toList());
      } else if (koleksi == 'tugas') {
        await _db.gantiData(
            koleksi, uid, _tugas.map((t) => t.toMap()).toList());
      }
    } catch (e) {
      debugPrint('SQLITE ERROR: $e');
    }
  }

  Future<void> simpanCatatan(Catatan c) async => _simpan('catatan', c.toMap());
  Future<void> simpanJadwal(Jadwal j) async => _simpan('jadwal', j.toMap());
  Future<void> simpanTugas(Tugas t) async => _simpan('tugas', t.toMap());

  void _simpan(String koleksi, Map<String, Object?> data) {
    final uid = _uid;
    if (uid != null) _store?.simpan(uid, koleksi, data);
  }

  Future<void> hapus(String tabel, int id) async {
    final uid = _uid;
    if (uid != null) _store?.hapus(uid, tabel, id);
  }

  @override
  void dispose() {
    _authSub?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}