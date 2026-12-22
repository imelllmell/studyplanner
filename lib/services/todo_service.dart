import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Todo {
  Todo({this.id, required this.title, this.completed = false});

  final int? id;
  final String title;
  final bool completed;

  factory Todo.fromJson(Map<String, dynamic> j) => Todo(
    id: j['id'] as int?,
    title: j['title'] as String,
    completed: j['completed'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'completed': completed,
  };
}

class TodoService {
  static const _cache = 'cache_todos';
  final _url = Uri.parse('https://jsonplaceholder.typicode.com/todos');

  /// GET. Jika gagal (misalnya offline), pakai cache.
  Future<List<Todo>> ambil() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final res = await http.get(_url).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) throw Exception('Kode ${res.statusCode}');
      await prefs.setString(_cache, res.body);
      return _baca(res.body);
    } catch (e) {
      final lama = prefs.getString(_cache);
      if (lama == null) rethrow;
      return _baca(lama);
    }
  }

  /// POST. JSONPlaceholder hanya mensimulasikan, data tidak disimpan.
  Future<Todo> kirim(String judul) async {
    final res = await http
        .post(
          _url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(Todo(title: judul).toJson()),
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 201) throw Exception('Kode ${res.statusCode}');
    return Todo.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<int> jumlahCache() async {
    final isi = (await SharedPreferences.getInstance()).getString(_cache);
    return isi == null ? 0 : _baca(isi).length;
  }

  Future<void> hapusCache() async =>
      (await SharedPreferences.getInstance()).remove(_cache);

  List<Todo> _baca(String isi) => (jsonDecode(isi) as List)
      .map((e) => Todo.fromJson(e as Map<String, dynamic>))
      .toList();
}

class Riwayat {
  static const _kunci = 'riwayat';

  static Future<List<String>> semua() async =>
      (await SharedPreferences.getInstance()).getStringList(_kunci) ?? [];

  static Future<void> catat(String aksi) async {
    final prefs = await SharedPreferences.getInstance();
    final waktu = DateTime.now().toString().substring(0, 16);
    final daftar = ['$aksi|$waktu', ...?prefs.getStringList(_kunci)];
    await prefs.setStringList(_kunci, daftar.take(50).toList());
  }
}
