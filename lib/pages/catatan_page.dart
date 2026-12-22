import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/catatan.dart';
import '../state/study_state.dart';
import 'catatan_detail_page.dart';
import 'form_page.dart';
import 'komponen.dart';

Future<bool> bukaFormCatatan(BuildContext context, [Catatan? c]) async {
  final state = context.read<StudyState>();
  final pesan = ScaffoldMessenger.of(context);
  final hasil = await Navigator.push<HasilForm>(
    context,
    MaterialPageRoute(
      builder: (_) => FormPage(
        judul: c == null ? 'Tambah Catatan' : 'Ubah Catatan',
        label: const ['Judul', 'Mata kuliah', 'Isi'],
        awal: c == null ? null : [c.judul, c.mataKuliah, c.isi],
        penting: c?.penting ?? false,
      ),
    ),
  );
  if (hasil == null) return false;
  final [judul, mk, isi] = hasil.isian;
  await state.simpanCatatan(Catatan(
      id: c?.id, judul: judul, mataKuliah: mk, isi: isi, penting: hasil.penting));
  pesan.showSnackBar(
      SnackBar(content: Text(c == null ? 'Catatan ditambahkan' : 'Catatan diperbarui')));
  return true;
}

class CatatanPage extends StatelessWidget {
  const CatatanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudyState>();
    final matkul = state.catatan.map((c) => c.mataKuliah).toSet();
    final tampil = state.catatanTampil;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            onChanged: context.read<StudyState>().cari,
            decoration: InputDecoration(
              hintText: 'Cari catatan...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final m in <String?>[null, ...matkul])
                pilihanChip(context, m ?? 'Semua', state.filterMatkul == m,
                    () => context.read<StudyState>().pilihFilter(m)),
            ],
          ),
        ),
        Expanded(
          child: tampil.isEmpty
              ? const KosongView(ikon: Icons.note_alt_outlined, teks: 'Tidak ada catatan')
              : ListView(padding: const EdgeInsets.only(bottom: 88), children: [
                  for (final c in tampil)
                    Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => CatatanDetailPage(catatan: c)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                tagPill(context, c.mataKuliah),
                                const Spacer(),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(
                                      c.penting ? Icons.star : Icons.star_border,
                                      color: c.penting ? Colors.amber : null),
                                  onPressed: () => context
                                      .read<StudyState>()
                                      .simpanCatatan(c.copyWith(penting: !c.penting)),
                                ),
                              ]),
                              Text(c.judul,
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Text(c.isi,
                                    maxLines: 3, overflow: TextOverflow.ellipsis),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ]),
        ),
      ]),
      floatingActionButton: FloatingActionButton(
        heroTag: 'tambahCatatan',
        onPressed: () => bukaFormCatatan(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
