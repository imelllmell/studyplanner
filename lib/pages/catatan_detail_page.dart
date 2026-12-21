import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/catatan.dart';
import '../state/study_state.dart';
import 'catatan_page.dart';

class CatatanDetailPage extends StatelessWidget {
  final Catatan catatan;
  const CatatanDetailPage({super.key, required this.catatan});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(catatan.judul), actions: [
        IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () async {
            final tersimpan = await bukaFormCatatan(context, catatan);
            if (tersimpan && context.mounted) Navigator.pop(context);
          },
        ),
        IconButton(
          icon: const Icon(Icons.delete),
          onPressed: () async {
            await context.read<StudyState>().hapus('catatan', catatan.id!);
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Text(catatan.isi),
      ),
    );
  }
}
