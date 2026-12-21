import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthState extends ChangeNotifier {
  String _nama = 'Mahasiswa';
  String get nama => _nama;

  Future<void> muat() async {
    final prefs = await SharedPreferences.getInstance();
    _nama = prefs.getString('nama') ?? _nama;
    notifyListeners();
  }

  Future<void> ubahNama(String nama) async {
    if (nama.trim().isEmpty) return;
    _nama = nama.trim();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nama', _nama);
  }
}
