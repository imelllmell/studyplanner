import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/jadwal.dart';
import '../state/study_state.dart';
import 'form_page.dart';
import 'komponen.dart';

const _hari = {
  'Sen': 'senin', 'Sel': 'selasa', 'Rab': 'rabu', 'Kam': 'kamis',
  'Jum': 'jumat', 'Sab': 'sabtu', 'Min': 'minggu',
};

class JadwalPage extends StatelessWidget {
  const JadwalPage({super.key});

  Future<void> _buka(BuildContext context, [Jadwal? j]) async {
    final state = context.read<StudyState>();
    final pesan = ScaffoldMessenger.of(context);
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
    pesan.showSnackBar(
        SnackBar(content: Text(j == null ? 'Jadwal ditambahkan' : 'Jadwal diperbarui')));
  }

  Future<void> _hapus(BuildContext context, Jadwal j) async {
    final state = context.read<StudyState>();
    final pesan = ScaffoldMessenger.of(context);
    if (!await konfirmasiHapus(context, j.mataKuliah)) return;
    await state.hapus('jadwal', j.id!);
    pesan.showSnackBar(const SnackBar(content: Text('Jadwal dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudyState>();
    final tampil = state.jadwalTampil;
    final w = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Row(children: [
            Text('${tampil.length} jadwal', style: Theme.of(context).textTheme.bodyMedium),
            const Spacer(),
            tagPill(context, '● Tersimpan lokal'),
          ]),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              pilihanChip(context, 'Semua', state.hariFilter == null,
                  () => context.read<StudyState>().pilihHari(null)),
              for (final e in _hari.entries)
                pilihanChip(context, e.key, state.hariFilter == e.value,
                    () => context.read<StudyState>().pilihHari(e.value)),
            ],
          ),
        ),
        Expanded(
          child: tampil.isEmpty
              ? const KosongView(ikon: Icons.event_busy, teks: 'Tidak ada jadwal')
              : ListView(padding: const EdgeInsets.only(top: 4, bottom: 88), children: [
                  for (final j in tampil)
                    Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _buka(context, j),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(children: [
                            Container(
                              width: 76,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                  color: w.primaryContainer,
                                  borderRadius: BorderRadius.circular(12)),
                              child: Text(j.jam,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: w.onPrimaryContainer)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(j.mataKuliah,
                                      style: const TextStyle(
                                          fontSize: 16, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 6),
                                  Row(children: [
                                    const Icon(Icons.place, size: 16),
                                    const SizedBox(width: 4),
                                    Text(j.ruang),
                                  ]),
                                  const SizedBox(height: 2),
                                  Row(children: [
                                    const Icon(Icons.event, size: 16),
                                    const SizedBox(width: 4),
                                    Text(j.hari[0].toUpperCase() + j.hari.substring(1))
                                  ]),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _hapus(context, j),
                            ),
                          ]),
                        ),
                      ),
                    ),
                ]),
        ),
      ]),
      floatingActionButton: FloatingActionButton(
        heroTag: 'tambahJadwal',
        onPressed: () => _buka(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
