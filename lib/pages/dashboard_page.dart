import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/auth_state.dart';
import '../state/study_state.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final nama = context.watch<AuthState>().nama;
    final jumlah = context.select<StudyState, int>((s) => s.catatan.length);
    return Center(child: Text('Halo, $nama\nJumlah catatan: $jumlah'));
  }
}