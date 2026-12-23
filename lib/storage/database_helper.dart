import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/draft.dart';
import '../models/post.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Future<Database>? _opening;

  Future<Database> get database => _opening ??= _open();

  Future<Database> _open() async {
    final basePath = await getDatabasesPath();
    final path = join(basePath, 'studyplanner.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await _buatTabel(db);
      },
      onOpen: (db) async {
        await _buatTabel(db);
      },
    );
  }

  Future<void> _buatTabel(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS jadwal(
        uid TEXT NOT NULL,
        id INTEGER NOT NULL,
        mata_kuliah TEXT NOT NULL,
        hari TEXT NOT NULL,
        jam TEXT NOT NULL,
        ruang TEXT NOT NULL,
        PRIMARY KEY (uid, id)
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS tugas(
        uid TEXT NOT NULL,
        id INTEGER NOT NULL,
        judul TEXT NOT NULL,
        tenggat TEXT NOT NULL,
        selesai INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (uid, id)
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS posts_cache(
        id INTEGER PRIMARY KEY,
        user_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS drafts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        created_at TEXT NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // ---------- jadwal & tugas (offline) ----------
  Future<void> gantiData(
    String tabel,
    String uid,
    List<Map<String, Object?>> data,
  ) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(tabel, where: 'uid = ?', whereArgs: [uid]);
      for (final baris in data) {
        await txn.insert(
          tabel,
          {...baris, 'uid': uid},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<List<Map<String, Object?>>> ambilData(String tabel, String uid) async {
    final db = await database;
    return db.query(tabel, where: 'uid = ?', whereArgs: [uid]);
  }

  // ---------- cache post ----------
  Future<void> replaceCachedPosts(List<Post> posts) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('posts_cache');
      final batch = txn.batch();
      for (final post in posts) {
        batch.insert('posts_cache', post.toMap());
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<Post>> getCachedPosts() async {
    final db = await database;
    final rows = await db.query('posts_cache', orderBy: 'id ASC');
    return rows.map(Post.fromMap).toList();
  }

  Future<int> clearCachedPosts() async {
    final db = await database;
    return db.delete('posts_cache');
  }

  Future<int> countCachedPosts() async {
    final db = await database;
    final rows = await db.rawQuery('SELECT COUNT(*) FROM posts_cache');
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  // ---------- draf ----------
  Future<int> insertDraft(Draft draft) async {
    final db = await database;
    final map = draft.toMap()..remove('id');
    return db.insert('drafts', map);
  }

  Future<List<Draft>> getPendingDrafts() async {
    final db = await database;
    final rows = await db.query(
      'drafts',
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'id ASC',
    );
    return rows.map(Draft.fromMap).toList();
  }

  Future<int> markDraftSynced(int id) async {
    final db = await database;
    return db.update(
      'drafts',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> countPendingDrafts() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM drafts WHERE synced = 0',
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }
}