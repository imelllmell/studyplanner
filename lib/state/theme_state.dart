import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeState extends ChangeNotifier {
  bool _gelap = false;
  bool get gelap => _gelap;

  Future<void> muat() async {
    final prefs = await SharedPreferences.getInstance();
    _gelap = prefs.getBool('tema_gelap') ?? false;
    notifyListeners();
  }

  Future<void> ubah(bool nilai) async {
    _gelap = nilai;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('tema_gelap', nilai);
  }
}
