import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/catatan.dart';
import '../state/study_state.dart';
import 'catatan_detail_page.dart';
import 'form_page.dart';

Future<bool> bukaFormCatatan(BuildContext context, [Catatan? c]) async {
  final state = context.read<StudyState>();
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
  return true;
}

class CatatanPage extends StatefulWidget {
  const CatatanPage({super.key});

  @override
  State<CatatanPage> createState() => _CatatanPageState();
}

class _CatatanPageState extends State<CatatanPage> {
  String? _filter; // pilihan tampilan lokal

  @override
  Widget build(BuildContext context) {
    final semua = context.watch<StudyState>().catatan;
    final matkul = semua.map((c) => c.mataKuliah).toSet();
    final filter = matkul.contains(_filter) ? _filter : null;
    return Scaffold(
      body: ListView(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DropdownButton<String?>(
            isExpanded: true,
            value: filter,
            items: [
              const DropdownMenuItem(value: null, child: Text('Semua mata kuliah')),
              for (final m in matkul) DropdownMenuItem(value: m, child: Text(m)),
            ],
            onChanged: (v) => setState(() => _filter = v),
          ),
        ),
        for (final c in semua)
          if (filter == null || c.mataKuliah == filter)
            Card(
              child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFD6E8FF),
                child: Icon(Icons.note_alt, color: Color(0xFF1E66D0)),
              ),
              title: Text(c.judul,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(c.mataKuliah),
              trailing: c.penting
                  ? const Icon(Icons.star, color: Colors.amber)
                  : null,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => CatatanDetailPage(catatan: c)),
              ),
            )),
      ]),
      floatingActionButton: FloatingActionButton(
        heroTag: 'tambahCatatan',
        onPressed: () => bukaFormCatatan(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
