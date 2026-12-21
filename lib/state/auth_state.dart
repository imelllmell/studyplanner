import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthState extends ChangeNotifier {
  static const _kunci = ['nama', 'nim', 'email', 'umur', 'status', 'telepon'];
  List<String> _data = ['Mahasiswa', '', '', '', '', ''];

  /// Urutan: nama, NIM, email, umur, status, telepon.
  List<String> get data => List.unmodifiable(_data);
  String get nama => _data[0];

  Future<void> muat() async {
    final prefs = await SharedPreferences.getInstance();
    _data = [
      for (var i = 0; i < _kunci.length; i++)
        prefs.getString(_kunci[i]) ?? _data[i]
    ];
    notifyListeners();
  }

  Future<void> simpanProfil(List<String> baru) async {
    _data = List.of(baru);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    for (var i = 0; i < _kunci.length; i++) {
      await prefs.setString(_kunci[i], _data[i]);
    }
  }
}
