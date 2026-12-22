import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/auth_state.dart';
import '../state/theme_state.dart';
import 'form_page.dart';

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
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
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
      appBar: AppBar(title: const Text('Profil')),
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
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text('Tema gelap'),
            value: context.watch<ThemeState>().gelap,
            onChanged: context.read<ThemeState>().ubah,
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Keluar'),
            subtitle: Text(email.isEmpty ? 'Keluar dari akun' : 'Masuk sebagai $email'),
            onTap: () => _keluar(context),
          ),
        ),
      ]),
    );
  }
}