
import 'package:flutter/material.dart';
import '../services/post_repository.dart';
import 'create_post_page.dart';
import 'post_detail_page.dart';
import 'profil_drawer.dart';

class PostsPage extends StatefulWidget {
  const PostsPage({super.key});

  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  final _repo = PostRepository();

  late Future<PostsResult> _futurePosts;

  String _query = '';
  int _pending = 0;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _futurePosts = _repo.loadPosts();
    _loadPending();
  }

  // Mengambil jumlah draft lokal
  Future<void> _loadPending() async {
    final count = await _repo.pendingCount();

    if (!mounted) return;

    setState(() {
      _pending = count;
    });
  }

  // Memuat ulang daftar post dan jumlah draft
  Future<void> _reload() async {
    setState(() {
      _futurePosts = _repo.loadPosts();
    });

    await _loadPending();
  }

  // Mencoba mengirim draft ke server
  Future<void> _syncDrafts() async {
    if (_isSyncing) return;

    if (_pending == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak ada draft yang perlu disinkronkan'),
        ),
      );
      return;
    }

    setState(() {
      _isSyncing = true;
    });

    try {
      final count = await _repo.syncDrafts();

      await _reload();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            count > 0
                ? '$count draft berhasil disinkronkan'
                : 'Tidak ada draft baru',
          ),
        ),
      );
    } catch (e) {
      await _loadPending();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Belum dapat terhubung. Draft tetap tersimpan secara lokal',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
        });
      }
    }
  }

  // Tombol Coba lagi
  Future<void> _retry() async {
    if (_pending > 0) {
      await _syncDrafts();
    } else {
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const ProfilDrawer(),

      appBar: AppBar(
        title: const Text('Data Cloud'),
        actions: [
          IconButton(
            tooltip: 'Sinkronisasi draft',
            onPressed: _isSyncing ? null : _syncDrafts,
            icon: _isSyncing
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : Badge(
                    isLabelVisible: _pending > 0,
                    label: Text('$_pending'),
                    child: const Icon(Icons.cloud_upload),
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Buat Post'),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreatePostPage(),
            ),
          );

          if (mounted) {
            await _reload();
          }
        },
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari berdasarkan judul',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _query = value.trim().toLowerCase();
                });
              },
            ),
          ),

          Expanded(
            child: FutureBuilder<PostsResult>(
              future: _futurePosts,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Error: ${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          FilledButton(
                            onPressed: _retry,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final result = snapshot.data;
                final all = result?.posts ?? [];

                final posts = all.where((p) {
                  return p.title.toLowerCase().contains(_query);
                }).toList();

                return Column(
                  children: [
                    if (result != null && result.fromCache)
                      MaterialBanner(
                        leading: const Icon(Icons.cloud_off),
                        content: const Text(
                          'Mode offline: menampilkan data tersimpan',
                        ),
                        actions: [
                          TextButton(
                            onPressed: _retry,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),

                    Expanded(
                      child: posts.isEmpty
                          ? Center(
                              child: Text(
                                all.isEmpty
                                    ? 'Data kosong'
                                    : 'Tidak ada hasil untuk "$_query"',
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _retry,
                              child: ListView.builder(
                                itemCount: posts.length,
                                itemBuilder: (context, index) {
                                  final post = posts[index];

                                  return ListTile(
                                    leading: CircleAvatar(
                                      child: Text('${post.id}'),
                                    ),
                                    title: Text(post.title),
                                    subtitle: Text(
                                      post.body,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              PostDetailPage(post: post),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
