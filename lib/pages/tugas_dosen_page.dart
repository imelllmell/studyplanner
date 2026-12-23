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
  late Future<List<Todo>> _data = _service.ambil();

  void _pesan(String teks) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(teks)));

  Future<void> _buat() async {
    var judul = '';
    final kirim = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Buat Tugas'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Judul tugas'),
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
      if (mounted) _pesan('Terkirim (simulasi), id ${hasil.id}');
    } catch (_) {
      if (mounted) _pesan('Gagal mengirim. Periksa koneksi internet.');
    }
  }

  Future<void> _ambil(Todo todo) async {
    await context.read<StudyState>().simpanTugas(
          Tugas(
            judul: todo.title,
            tenggat: DateTime.now().add(const Duration(days: 7)),
          ),
        );
    if (mounted) _pesan('Ditambahkan ke tugas, tenggat 7 hari lagi');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tugas dari Dosen')),
      floatingActionButton: FloatingActionButton(
        onPressed: _buat,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Todo>>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: FilledButton(
                onPressed: () => setState(() {
                  _data = _service.ambil();
                }),
                child: const Text('Gagal memuat. Coba lagi'),
              ),
            );
          }
          final daftar = snapshot.data ?? [];
          if (daftar.isEmpty) {
            return const Center(child: Text('Belum ada tugas dari dosen'));
          }
          return ListView.builder(
            itemCount: daftar.length,
            itemBuilder: (context, i) => ListTile(
              title: Text(daftar[i].title),
              subtitle: Text(daftar[i].completed ? 'Selesai' : 'Belum selesai'),
              trailing: IconButton(
                tooltip: 'Tambahkan ke tugas saya',
                icon: const Icon(Icons.add_task),
                onPressed: () => _ambil(daftar[i]),
              ),
            ),
          );
        },
      ),
    );
  }
}
