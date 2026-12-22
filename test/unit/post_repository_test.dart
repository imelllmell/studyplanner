import 'package:flutter_test/flutter_test.dart';
import 'package:studyplanner/models/post.dart';
import 'package:studyplanner/services/post_repository.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeApiService api;
  late FakeDatabase db;
  late PostRepository repo;

  const posts = [
    Post(userId: 1, id: 1, title: 'A', body: 'a'),
    Post(userId: 1, id: 2, title: 'B', body: 'b'),
  ];

  setUp(() {
    api = FakeApiService();
    db = FakeDatabase();
    repo = PostRepository(api: api, db: db);
  });

  test('online: mengembalikan data server dan memperbarui cache', () async {
    api.posts = posts;
    final result = await repo.loadPosts();
    expect(result.fromCache, isFalse);
    expect(db.cache.length, 2);
  });

  test('offline dengan cache: mengembalikan data cache', () async {
    db.cache = [posts.first];
    api.fail = true;
    final result = await repo.loadPosts();
    expect(result.fromCache, isTrue);
    expect(result.posts.single.id, 1);
  });

  test('offline tanpa cache: error diteruskan', () async {
    api.fail = true;
    await expectLater(repo.loadPosts(), throwsException);
  });

  test('offline submit disimpan jadi draf lalu sync saat online', () async {
    api.fail = true;
    final created = await repo.submitOrSaveDraft('Judul', 'Isi panjang');
    expect(created, isNull);
    expect(await repo.pendingCount(), 1);

    api.fail = false;
    final synced = await repo.syncDrafts();
    expect(synced, 1);
    expect(await repo.pendingCount(), 0);
  });
}