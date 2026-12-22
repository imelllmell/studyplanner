import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/catatan.dart';
import '../models/jadwal.dart';
import '../models/tugas.dart';
import '../notifications/notifikasi_service.dart';
import '../services/firestore_service.dart';

class StudyState extends ChangeNotifier {
  StudyState({bool pantauAkun = true}) {
    if (pantauAkun) {
      _authSub = FirebaseAuth.instance.authStateChanges().listen(_gantiUser);
    }
  }

  late final _store = FirestoreService();

  StreamSubscription<User?>? _authSub;
  final List<StreamSubscription> _subs = [];
  String? _uid;
  List<Catatan> _catatan = [];
  List<Jadwal> _jadwal = [];
  List<Tugas> _tugas = [];

  List<Catatan> get catatan => List.unmodifiable(_catatan);
  List<Jadwal> get jadwal => List.unmodifiable(_jadwal);
  List<Tugas> get tugas => List.unmodifiable(_tugas);

  // Filter jadwal per hari
  String? _hari;
  String? get hariFilter => _hari;

  void pilihHari(String? hari) {
    _hari = hari;
    notifyListeners();
  }

  List<Jadwal> get jadwalTampil => _jadwal
      .where((j) => _hari == null || j.hari.toLowerCase() == _hari)
      .toList();

  // Pencarian dan filter catatan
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

    final cocok = _catatan.where(
      (c) =>
          (matkul == null || c.mataKuliah == matkul) &&
          (k.isEmpty ||
              c.judul.toLowerCase().contains(k) ||
              c.isi.toLowerCase().contains(k)),
    );

    return [
      ...cocok.where((c) => c.penting),
      ...cocok.where((c) => !c.penting),
    ];
  }

  // Menyimpan filter mata kuliah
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

  // Memantau perubahan akun Firebase
  void _gantiUser(User? user) {
    if (user?.uid == _uid) return;

    _uid = user?.uid;

    for (final s in _subs) {
      s.cancel();
    }

    _subs.clear();

    _catatan = [];
    _jadwal = [];
    _tugas = [];

    NotifikasiService.jadwalkan([]);

    notifyListeners();

    final uid = _uid;
    if (uid == null) return;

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
        ..sort(
          (a, b) => urutan(a) != urutan(b)
              ? urutan(a).compareTo(urutan(b))
              : a.jam.compareTo(b.jam),
        );
    });

    _pantau(uid, 'tugas', (data) {
      _tugas = data.map(Tugas.fromMap).toList()
        ..sort((a, b) => a.tenggat.compareTo(b.tenggat));

      // Memperbarui pengingat ketika data tugas berubah.
      NotifikasiService.jadwalkan(_tugas);
    });
  }

  // Memantau data dari Firestore
  void _pantau(
    String uid,
    String koleksi,
    void Function(List<Map<String, dynamic>>) isi,
  ) {
    _subs.add(
      _store.pantau(uid, koleksi).listen((data) {
        isi(data);
        notifyListeners();
      }, onError: (e) => debugPrint('FIRESTORE ERROR: $e')),
    );
  }

  // Menyimpan catatan, jadwal, dan tugas ke Firestore
  Future<void> simpanCatatan(Catatan c) async {
    _simpan('catatan', c.toMap());
  }

  Future<void> simpanJadwal(Jadwal j) async {
    _simpan('jadwal', j.toMap());
  }

  Future<void> simpanTugas(Tugas t) async {
    _simpan('tugas', t.toMap());
  }

  void _simpan(String koleksi, Map<String, Object?> data) {
    final uid = _uid;

    if (uid != null) {
      _store.simpan(uid, koleksi, data);
    }
  }

  // Menghapus data dari Firestore
  Future<void> hapus(String tabel, int id) async {
    final uid = _uid;

    if (uid != null) {
      _store.hapus(uid, tabel, id);
    }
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
