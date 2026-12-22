import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

class AuthState extends ChangeNotifier {
  AuthState({AuthService? auth}) : _auth = auth ?? AuthService() {
    _user = _auth.currentUser;
    _sub = _auth.authChanges.listen((u) {
      _user = u;
      notifyListeners();
    });
  }

  final AuthService _auth;
  late final StreamSubscription<User?> _sub;

  User? _user;
  bool _loading = false;
  String? _error;

  User? get user => _user;
  bool get loading => _loading;
  String? get error => _error;

  String get nama {
    final n = _user?.displayName;
    if (n != null && n.isNotEmpty) return n;
    final e = _user?.email;
    return e != null ? e.split('@').first : 'Mahasiswa';
  }

  Future<bool> _jalankan(Future<void> Function() aksi) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await aksi();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = AuthService.pesanError(e);
      return false;
    } catch (_) {
      _error = 'Terjadi kesalahan. Coba lagi.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) =>
      _jalankan(() => _auth.login(email, password));

  Future<bool> register(String nama, String email, String password) =>
      _jalankan(() async {
        await _auth.register(nama, email, password);
        _user = _auth.currentUser;
      });

  Future<void> logout() => _auth.logout();

  Future<void> ubahNama(String nama) async {
    await _user?.updateDisplayName(nama.trim());
    await _user?.reload();
    _user = _auth.currentUser;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}