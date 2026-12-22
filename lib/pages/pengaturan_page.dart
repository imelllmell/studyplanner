import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/auth_state.dart';
import '../state/theme_state.dart';
import '../state/study_state.dart';
import 'form_page.dart';
import 'komponen.dart';

class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});

  Future<void> _edit(BuildContext context) async {
    final auth = context.read<AuthState>();
    final hasil = await Navigator.push<HasilForm>(
      context,
      MaterialPageRoute(
        builder: (_) => FormPage(
          judul: 'Edit Profil',
          label: const ['Nama', 'NIM', 'Email', 'Umur', 'Status', 'No. telepon'],
          awal: auth.data,
        ),
      ),
    );
    if (hasil != null) await auth.simpanProfil(hasil.isian);
  }

  Future<void> _keluar(BuildContext context) async {
    final auth = context.read<AuthState>();
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Keluar')),
        ],
      ),
    );
    if (yakin == true) await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AuthState>().data;
    final [nama, nim, email, umur, status, telepon] = data;
    final warna = Theme.of(context).colorScheme;
    final teks = Theme.of(context).textTheme;

    Widget baris(IconData ikon, String isi) => ListTile(
          leading: Icon(ikon),
          title: Text(isi.isEmpty ? '-' : isi),
        );

    return Scaffold(
      appBar: headerBar(context, 'Profil'),
      backgroundColor: Colors.transparent,
      body: ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: warna.primary,
                child: Text(nama[0].toUpperCase(),
                    style: TextStyle(fontSize: 32, color: warna.onPrimary)),
              ),
              const SizedBox(height: 12),
              Text(nama, style: teks.headlineSmall),
              Text(nim.isEmpty ? 'NIM belum diisi' : nim),
              const Divider(height: 32),
              baris(Icons.email, email),
              baris(Icons.cake, umur.isEmpty ? '' : '$umur tahun'),
              baris(Icons.school, status),
              baris(Icons.phone, telepon),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: FilledButton.tonalIcon(
            onPressed: () => _edit(context),
            icon: const Icon(Icons.edit),
            label: const Text('Edit Profil'),
          ),
        ),
        _label(context, 'TAMPILAN & PREFERENSI'),
        Card(
          child: Column(children: [
            SwitchListTile(
              title: const Text('Mode gelap'),
              value: context.watch<ThemeState>().gelap,
              onChanged: context.read<ThemeState>().ubah,
            ),
            const Divider(height: 1),
            ListTile(
              title: const Text('Mata kuliah terakhir'),
              trailing: Text(
                context.select<StudyState, String?>((s) => s.filterMatkul) ?? '-',
                style: TextStyle(color: warna.primary, fontWeight: FontWeight.bold),
              ),
            ),
          ]),
        ),
        _label(context, 'PENYIMPANAN LOKAL (SQLITE)'),
        Card(
          child: Column(children: [
            _baris('Jadwal', '${context.select<StudyState, int>((s) => s.jadwal.length)} jadwal', warna),
            const Divider(height: 1),
            _baris('Catatan', '${context.select<StudyState, int>((s) => s.catatan.length)} catatan', warna),
            const Divider(height: 1),
            _baris('Tugas', '${context.select<StudyState, int>((s) => s.tugas.length)} tugas', warna),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14)),
            onPressed: () => _keluar(context),
            child: const Text('Keluar'),
          ),
        ),
      ]),
    );
  }

  Widget _label(BuildContext context, String teks) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
        child: Text(teks,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
      );

  Widget _baris(String nama, String nilai, ColorScheme w) => ListTile(
        title: Text(nama),
        trailing: Text(nilai,
            style: TextStyle(color: w.primary, fontWeight: FontWeight.bold)),
      );
}
