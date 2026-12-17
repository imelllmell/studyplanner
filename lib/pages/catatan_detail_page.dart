import 'package:flutter/material.dart';
import '../models/catatan.dart';

class CatatanDetailPage extends StatelessWidget {
  final Catatan catatan;
  const CatatanDetailPage({super.key, required this.catatan});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(catatan.judul)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(catatan.isi),
      ),
    );
  }
}