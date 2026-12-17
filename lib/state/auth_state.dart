import 'package:flutter/foundation.dart';

class AuthState extends ChangeNotifier {
  String _nama = 'Mahasiswa';
  String get nama => _nama;

  void ubahNama(String nama) {
    _nama = nama;
    notifyListeners();
  }
}