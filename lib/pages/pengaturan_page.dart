import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/auth_state.dart';
import '../state/theme_state.dart';

class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final nama = context.watch<AuthState>().nama;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(padding: const EdgeInsets.symmetric(vertical: 24), children: [
        const CircleAvatar(
          radius: 48,
          backgroundColor: Color(0xFF1E66D0),
          child: Icon(Icons.person, size: 56, color: Colors.white),
        ),
        const SizedBox(height: 12),
        Text(nama,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: TextFormField(
              initialValue: nama,
              decoration: const InputDecoration(
                  labelText: 'Ubah nama, lalu tekan Enter'),
              onFieldSubmitted: context.read<AuthState>().ubahNama,
            ),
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
        const Card(
          child: ListTile(
            enabled: false,
            leading: Icon(Icons.logout),
            title: Text('Keluar'),
            subtitle: Text('Aktif setelah login Firebase dibuat'),
          ),
        ),
      ]),
    );
  }
}
