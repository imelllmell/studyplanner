import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import '../messaging/messaging_service.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthState extends ChangeNotifier {
  AuthState({
    AuthService? auth,
    FirestoreService? store,
    Future<String?> Function()? tokenProvider,
  })  : _auth = auth ?? AuthService(),
        _store = store ?? FirestoreService(),
        _tokenProvider = tokenProvider ?? getDeviceToken {
    _user = _auth.currentUser;
    _sub = _auth.authChanges.listen((u) {
      _user = u;
      notifyListeners();
      if (_dimuat && !_loading) _sinkronProfil();
    });
  }

  final AuthService _auth;
  final FirestoreService _store;
  final Future<String?> Function() _tokenProvider;
  late final StreamSubscription<AuthUser?> _sub;

  AuthUser? _user;
  bool _loading = false;
  String? _error;
  bool _dimuat = false;

  UserProfile _profil = const UserProfile(nama: 'Mahasiswa', email: '');
  final List<String> _activities = [];

  AuthUser? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get sudahLogin => _user != null;

  UserProfile get profil => _profil;
  String get nama => _profil.nama;
  List<String> get activities => List.unmodifiable(_activities);

  Future<void> muat() async {
    _dimuat = true;
    await _sinkronProfil();
    final u = _user;
    if (u != null) _saveDeviceToken(u.uid);
  }

  Future<void> _saveDeviceToken(String uid) async {
    final token = await _tokenProvider();
    if (token == null) return;
    try {
      _store.simpanProfil(uid, {'fcmToken': token});
    } catch (_) {}
  }

  void _addActivity(String message) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    _activities.insert(0, '[$hh:$mm] $message');
    if (_activities.length > 20) {
      _activities.removeLast();
    }
  }

  void recordActivity(String message) {
    _addActivity(message);
    notifyListeners();
  }

  Future<void> updateProfil({
    required String nama,
    required int umur,
    String? status,
    String? telepon,
  }) async {
    assert(nama.trim().isNotEmpty, 'Nama tidak boleh kosong');
    _profil = _profil.copyWith(
      nama: nama.trim(),
      umur: umur,
      status: status?.trim(),
      telepon: telepon?.trim(),
    );
    _addActivity('Profil diperbarui');
    notifyListeners();

    final u = _user;
    if (u == null) return;
    _store.simpanProfil(u.uid, _profil.toMap());
  }

  Future<void> _sinkronProfil({String? namaBaru, String? nim}) async {
    final u = _user;
    if (u == null) {
      _profil = const UserProfile(nama: 'Mahasiswa', email: '');
      notifyListeners();
      return;
    }

    final email = u.email ?? '';
    final dn = u.displayName;
    final namaAwal = namaBaru ??
        ((dn != null && dn.isNotEmpty)
            ? dn
            : (email.isNotEmpty ? email.split('@').first : 'Mahasiswa'));

    final awal = UserProfile(
      nama: namaAwal,
      nim: nim ?? '',
      email: email,
      umur: 18,
      status: 'Mahasiswa',
    );

    if (namaBaru != null) {
      _profil = awal;
      notifyListeners();
      _store.simpanProfil(u.uid, awal.toMap());
      return;
    }

    _profil = awal;
    notifyListeners();
    try {
      final tersimpan = await _store.ambilProfil(u.uid);
      if (_user?.uid != u.uid) return;
      if (tersimpan == null) {
        _store.simpanProfil(u.uid, awal.toMap());
        return;
      }
      _profil = UserProfile.fromMap(tersimpan);
      notifyListeners();
    } catch (e) {
      debugPrint('PROFIL ERROR: $e');
    }
  }

  Future<bool> _jalankan(Future<void> Function() aksi) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await aksi();
      return true;
    } on fb.FirebaseAuthException catch (e) {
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

  Future<bool> login(String email, String password) => _jalankan(() async {
        _user = await _auth.login(email, password);
        await _sinkronProfil();
        _addActivity('Login berhasil (${email.trim()})');
        if (_user != null) _saveDeviceToken(_user!.uid);
      });

  Future<bool> register(
    String nama,
    String nim,
    String email,
    String password,
  ) =>
      _jalankan(() async {
        _user = await _auth.register(nama, email, password);
        await _sinkronProfil(namaBaru: nama.trim(), nim: nim.trim());
        _addActivity('Registrasi akun baru (${email.trim()})');
        if (_user != null) _saveDeviceToken(_user!.uid);
      });

  Future<bool> resetKataSandi(String email) =>
      _jalankan(() => _auth.kirimResetKataSandi(email));

  Future<void> logout() async {
    final email = _profil.email;
    await _auth.logout();
    _user = null;
    _addActivity('Logout ($email)');
    _profil = const UserProfile(nama: 'Mahasiswa', email: '');
    notifyListeners();
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}