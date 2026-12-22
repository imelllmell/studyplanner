import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthState extends ChangeNotifier {
  AuthState({AuthService? auth}) : _auth = auth ?? AuthService() {
    _user = _auth.currentUser;
    _sub = _auth.authChanges.listen((u) {
      _user = u;
      notifyListeners();
      if (_dimuat && !_loading) _sinkronProfil();
    });
  }

  final AuthService _auth;
  late final StreamSubscription<User?> _sub;

  // ---- Firebase Authentication ----
  User? _user;
  bool _loading = false;
  String? _error;

  User? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get sudahLogin => _user != null;

  // ---- Profil (Firestore: users/{uid}) ----
  final _store = FirestoreService();
  static const _kunci = ['nama', 'nim', 'email', 'umur', 'status', 'telepon'];
  List<String> _data = ['Mahasiswa', '', '', '', '', ''];
  bool _dimuat = false;

  /// Urutan: nama, NIM, email, umur, status, telepon.
  List<String> get data => List.unmodifiable(_data);
  String get nama => _data[0];

  Future<void> muat() async {
    _dimuat = true;
    await _sinkronProfil();
  }

  Future<void> simpanProfil(List<String> baru) async {
    _data = List.of(baru);
    notifyListeners();
    final u = _user;
    if (u == null) return;
    _store.simpanProfil(u.uid, {
      for (var i = 0; i < _kunci.length; i++) _kunci[i]: _data[i],
    });
  }

  /// Ambil profil akun yang sedang masuk. Buat baru jika belum ada.
  Future<void> _sinkronProfil({String? namaBaru, String? nim}) async {
    final u = _user;
    if (u == null) {
      _data = ['Mahasiswa', '', '', '', '', ''];
      notifyListeners();
      return;
    }
    final email = u.email ?? '';
    final dn = u.displayName;
    final nama = namaBaru ??
        ((dn != null && dn.isNotEmpty) ? dn : email.split('@').first);
    final awal = [nama, nim ?? '', email, '', '', ''];

    // Akun baru daftar: langsung simpan.
    if (namaBaru != null) return simpanProfil(awal);

    _data = awal;
    notifyListeners();
    try {
      final tersimpan = await _store.ambilProfil(u.uid);
      if (_user?.uid != u.uid) return;
      if (tersimpan == null) return await simpanProfil(awal);
      _data = [for (final k in _kunci) tersimpan[k] as String? ?? ''];
      notifyListeners();
    } catch (e) {
      debugPrint('PROFIL ERROR: $e');
    }
  }

  // ---- Aksi login ----
  Future<bool> _jalankan(Future<void> Function() aksi) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await aksi();
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('AUTH ERROR: code=${e.code} message=${e.message}');
      _error = AuthService.pesanError(e);
      return false;
    } catch (e, st) {
      debugPrint('ERROR LAIN: $e\n$st');
      _error = 'Terjadi kesalahan. Coba lagi.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) =>
      _jalankan(() async {
        await _auth.login(email, password);
        _user = _auth.currentUser;
        await _sinkronProfil();
      });

  Future<bool> register(
          String nama, String nim, String email, String password) =>
      _jalankan(() async {
        await _auth.register(nama, email, password);
        _user = _auth.currentUser;
        await _sinkronProfil(namaBaru: nama.trim(), nim: nim.trim());
      });

  Future<bool> resetKataSandi(String email) =>
      _jalankan(() => _auth.kirimResetKataSandi(email));

  Future<void> logout() => _auth.logout();

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}