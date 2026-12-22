import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  Database? _db;

  Future<Database> get _database async => _db ??= await openDatabase(
    join(await getDatabasesPath(), 'studyplanner.db'),
    version: 1,
    onCreate: (db, _) async {
      await db.execute(
        'CREATE TABLE catatan('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, judul TEXT, isi TEXT, '
        'mata_kuliah TEXT, penting INTEGER)',
      );
      await db.execute(
        'CREATE TABLE jadwal('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, mata_kuliah TEXT, '
        'hari TEXT, jam TEXT, ruang TEXT)',
      );
    },
    onOpen: (db) async {
      await db.execute(
        'CREATE TABLE IF NOT EXISTS tugas('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, judul TEXT, '
        'tenggat TEXT, selesai INTEGER)',
      );
    },
  );

  Future<List<Map<String, Object?>>> semua(String tabel) async =>
      (await _database).query(tabel);

  /// Tambah jika id kosong, ubah jika id sudah ada.
  Future<void> simpan(String tabel, Map<String, Object?> data) async {
    final db = await _database;
    if (data['id'] == null) {
      await db.insert(tabel, data);
    } else {
      await db.update(tabel, data, where: 'id = ?', whereArgs: [data['id']]);
    }
  }

  Future<void> hapus(String tabel, int id) async =>
      (await _database).delete(tabel, where: 'id = ?', whereArgs: [id]);
}
