import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/study_state.dart';
import 'catatan_detail_page.dart';

class CatatanPage extends StatelessWidget {
  const CatatanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final daftar = context.watch<StudyState>().catatan;
    return ListView(
      children: [
        for (final c in daftar)
          ListTile(
            title: Text(c.judul),
            subtitle: Text(c.mataKuliah),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CatatanDetailPage(catatan: c),
              ),
            ),
          ),
      ],
    );
  }
}