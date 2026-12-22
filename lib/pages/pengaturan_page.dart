import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_profile.dart';
import '../state/auth_state.dart';
import '../state/study_state.dart';
import '../state/theme_state.dart';
import '../storage/settings_storage.dart';

import 'edit_profile_page.dart';
import 'profil_drawer.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  final _storage = SettingsStorage();

  String? _savedEmail;

  @override
  void initState() {
    super.initState();
    _muatEmail();
  }

  Future<void> _muatEmail() async {
    final email = await _storage.getLastEmail();

    if (!mounted) return;

    setState(() {
      _savedEmail = email;
    });
  }

  Future<void> _lupakanEmail() async {
    await _storage.clearLastEmail();
    await _muatEmail();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Email tersimpan telah dihapus')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profil = context.select<AuthState, UserProfile>((s) => s.profil);

    final inisial = profil.nama.isNotEmpty ? profil.nama[0].toUpperCase() : '?';

    final warna = Theme.of(context).colorScheme;
    final teks = Theme.of(context).textTheme;

    Widget baris(IconData ikon, String isi) {
      return ListTile(
        leading: Icon(ikon),
        title: Text(isi.isEmpty ? '-' : isi),
      );
    }

    return Scaffold(
      drawer: const ProfilDrawer(),

      appBar: AppBar(
        title: const Text(
          'Profil',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        foregroundColor: warna.onSurface,
        elevation: 0,
      ),

      backgroundColor: Colors.transparent,

      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          // INFORMASI PROFIL
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: warna.primary,
                    child: Text(
                      inisial,
                      style: TextStyle(fontSize: 32, color: warna.onPrimary),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(profil.nama, style: teks.headlineSmall),
                  Text(profil.nim.isEmpty ? 'NIM belum diisi' : profil.nim),
                  const Divider(height: 32),
                  baris(Icons.email, profil.email),
                  baris(Icons.cake, '${profil.umur} tahun'),
                  baris(Icons.school, profil.status),
                  baris(Icons.phone, profil.telepon),
                ],
              ),
            ),
          ),

          // EDIT PROFIL
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: FilledButton.tonalIcon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EditProfilePage()),
              ),
              icon: const Icon(Icons.edit),
              label: const Text('Edit Profil'),
            ),
          ),

          // TAMPILAN DAN PREFERENSI
          _label(context, 'TAMPILAN & PREFERENSI'),

          Card(
            child: Column(
              children: [
                Consumer<ThemeState>(
                  builder: (context, theme, child) => SwitchListTile(
                    secondary: const Icon(Icons.dark_mode),
                    title: const Text('Mode gelap'),
                    subtitle: const Text('Disimpan pada perangkat'),
                    value: theme.gelap,
                    onChanged: (v) => context.read<ThemeState>().ubah(v),
                  ),
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.filter_list),
                  title: const Text('Mata kuliah terakhir'),
                  trailing: Text(
                    context.select<StudyState, String?>(
                          (s) => s.filterMatkul,
                        ) ??
                        '-',
                    style: TextStyle(
                      color: warna.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('Email terakhir login'),
                  subtitle: Text(_savedEmail ?? 'Belum tersimpan'),
                  trailing: _savedEmail == null
                      ? null
                      : TextButton(
                          onPressed: _lupakanEmail,
                          child: const Text('Lupakan'),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(BuildContext context, String teks) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
    child: Text(
      teks,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(fontWeight: FontWeight.bold),
    ),
  );
}
