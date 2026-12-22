import 'package:flutter/material.dart';
import '../storage/settings_storage.dart';

class ThemeState extends ChangeNotifier {
  ThemeState([SettingsStorage? storage])
      : _storage = storage ?? SettingsStorage();

  final SettingsStorage _storage;
  bool _gelap = false;

  bool get gelap => _gelap;
  bool get isDark => _gelap;
  ThemeMode get mode => _gelap ? ThemeMode.dark : ThemeMode.light;

  Future<void> muat() async {
    _gelap = await _storage.getDarkMode();
    notifyListeners();
  }

  Future<void> ubah(bool nilai) async {
    if (_gelap == nilai) return;
    _gelap = nilai;
    notifyListeners();
    await _storage.setDarkMode(nilai);
  }
}