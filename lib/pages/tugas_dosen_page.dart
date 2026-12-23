
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tugas.dart';
import '../services/todo_service.dart';
import '../state/study_state.dart';

/// Tugas dari dosen, disimulasikan dengan /todos JSONPlaceholder.
class TugasDosenPage extends StatefulWidget {
  const TugasDosenPage({super.key});

  @override
  State<TugasDosenPage> createState() => _TugasDosenPageState();
}

class _TugasDosenPageState extends State<TugasDosenPage> {
  final _service = TodoService();
  final _searchController = TextEditingController();

  late Future<List<Todo>> _data = _service.ambil();

  String _kataKunci = '';

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(teks)),
    );
  }

  // Mengambil ulang data dari API.
  Future<void> _refresh() async {
    final dataBaru = _service.ambil();

    setState(() {
      _data = dataBaru;
    });

    try {
      await dataBaru;
    } catch (_) {
      // Error akan ditampilkan oleh FutureBuilder.
    }
  }

  // Membuat tugas melalui POST API.
  Future<void> _buat() async {
    var judul = '';

    final kirim = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Buat Tugas'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Judul tugas',
          ),
          onChanged: (v) => judul = v.trim(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );

    if (kirim != true || judul.isEmpty) return;

    try {
      final hasil = await _service.kirim(judul);

      if (mounted) {
        _pesan('Terkirim (simulasi), id ${hasil.id}');
      }
    } catch (_) {
      if (mounted) {
        _pesan('Gagal mengirim. Periksa koneksi internet.');
      }
    }
  }

  // Menambahkan tugas API ke daftar tugas pribadi.
  Future<void> _ambil(Todo todo) async {
    await context.read<StudyState>().simpanTugas(
      Tugas(
        judul: todo.title,
        tenggat: DateTime.now().add(
          const Duration(days: 7),
        ),
      ),
    );

    if (mounted) {
      _pesan('Ditambahkan ke tugas, tenggat 7 hari lagi');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas dari Dosen'),
        actions: [
          IconButton(
            tooltip: 'Refresh tugas',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _buat,
        tooltip: 'Buat Tugas',
        child: const Icon(Icons.add),
      ),

      body: Column(
        children: [
          // Kolom pencarian.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _kataKunci = value.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari berdasarkan judul tugas',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _kataKunci.isNotEmpty
                    ? IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _kataKunci = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Daftar tugas dari API.
          Expanded(
            child: FutureBuilder<List<Todo>>(
              future: _data,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Gagal memuat tugas dari API.',
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  );
                }

                final daftar = snapshot.data ?? [];

                final hasilPencarian = daftar.where((todo) {
                  return todo.title.toLowerCase().contains(_kataKunci);
                }).toList();

                if (daftar.isEmpty) {
                  return const Center(
                    child: Text('Belum ada tugas dari dosen'),
                  );
                }

                if (hasilPencarian.isEmpty) {
                  return const Center(
                    child: Text('Tugas tidak ditemukan'),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: hasilPencarian.length,
                    itemBuilder: (context, i) {
                      final todo = hasilPencarian[i];

                      return ListTile(
                        title: Text(todo.title),
                        subtitle: Text(
                          todo.completed
                              ? 'Selesai'
                              : 'Belum selesai',
                        ),
                        trailing: IconButton(
                          tooltip: 'Tambahkan ke tugas saya',
                          icon: const Icon(Icons.add_task),
                          onPressed: () => _ambil(todo),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
