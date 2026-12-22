import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/catatan.dart';
import '../state/study_state.dart';
import 'catatan_page.dart';
import 'komponen.dart';

class CatatanDetailPage extends StatelessWidget {
  final Catatan catatan;
  const CatatanDetailPage({super.key, required this.catatan});

  Future<void> _hapus(BuildContext context) async {
    final state = context.read<StudyState>();
    final pesan = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    if (!await konfirmasiHapus(context, catatan.judul)) return;
    await state.hapus('catatan', catatan.id!);
    pesan.showSnackBar(const SnackBar(content: Text('Catatan dihapus')));
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Catatan'), actions: [
        IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () async {
            final nav = Navigator.of(context);
            if (await bukaFormCatatan(context, catatan)) nav.pop();
          },
        ),
        IconButton(icon: const Icon(Icons.delete), onPressed: () => _hapus(context)),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          Expanded(
            child: Text(catatan.judul,
                style: Theme.of(context).textTheme.headlineSmall),
          ),
          if (catatan.penting) const Icon(Icons.star, color: Colors.amber),
        ]),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Chip(
            avatar: const Icon(Icons.school, size: 18),
            label: Text(catatan.mataKuliah),
          ),
        ),
        const Divider(height: 32),
        Text(catatan.isi, style: Theme.of(context).textTheme.bodyLarge),
      ]),
    );
  }
}
