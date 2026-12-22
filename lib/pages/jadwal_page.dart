import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/jadwal.dart';
import '../state/study_state.dart';
import 'form_page.dart';

class JadwalPage extends StatelessWidget {
  const JadwalPage({super.key});

  Future<void> _buka(BuildContext context, [Jadwal? j]) async {
    final state = context.read<StudyState>();
    final hasil = await Navigator.push<HasilForm>(
      context,
      MaterialPageRoute(
        builder: (_) => FormPage(
          judul: j == null ? 'Tambah Jadwal' : 'Ubah Jadwal',
          label: const ['Mata kuliah', 'Hari (Senin-Minggu)', 'Jam (08.00)', 'Ruang'],
          awal: j == null ? null : [j.mataKuliah, j.hari, j.jam, j.ruang],
        ),
      ),
    );
    if (hasil == null) return;
    final [mk, hari, jam, ruang] = hasil.isian;
    await state.simpanJadwal(
        Jadwal(id: j?.id, mataKuliah: mk, hari: hari, jam: jam, ruang: ruang));
  }

  @override
  Widget build(BuildContext context) {
    final daftar = context.watch<StudyState>().jadwal;
    return Scaffold(
      body: daftar.isEmpty
          ? const Center(child: Text('Belum ada jadwal'))
          : ListView(padding: const EdgeInsets.only(top: 10, bottom: 88), children: [
              for (final j in daftar)
                Card(
                  child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFD6E8FF),
                    child: Icon(Icons.school, color: Color(0xFF1E66D0)),
                  ),
                  title: Text(j.mataKuliah,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${j.hari}, ${j.jam} · ${j.ruang}'),
                  onTap: () => _buka(context, j),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () =>
                        context.read<StudyState>().hapus('jadwal', j.id!),
                  ),
                )),
            ]),
      floatingActionButton: FloatingActionButton(
        heroTag: 'tambahJadwal',
        onPressed: () => _buka(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
