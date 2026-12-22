import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_profile.dart';
import '../state/auth_state.dart';
import '../state/study_state.dart';
import '../state/theme_state.dart';
import '../storage/database_helper.dart';
import '../storage/settings_storage.dart';

import 'edit_profile_page.dart';
import 'history_page.dart';
import 'posts_page.dart';
import 'profil_drawer.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  final _db = DatabaseHelper.instance;
  final _storage = SettingsStorage();

  int _cachedPosts = 0;
  int _pendingDrafts = 0;
  String? _savedEmail;

  @override
  void initState() {
    super.initState();
    _muatInfoLokal();
  }

  Future<void> _muatInfoLokal() async {
    try {
      final posts = await _db.countCachedPosts();
      final drafts = await _db.countPendingDrafts();
      final email = await _storage.getLastEmail();

      if (!mounted) return;

      setState(() {
        _cachedPosts = posts;
        _pendingDrafts = drafts;
        _savedEmail = email;
      });
    } catch (e) {
      debugPrint('Gagal memuat informasi lokal: $e');
    }
  }

  Future<void> _hapusCache() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Cache Data Cloud?'),
        content: const Text(
          'Cache yang tersimpan akan dihapus. '
          'Data utama Jadwal, Catatan, dan Tugas tidak akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true) return;

    try {
      await _db.clearCachedPosts();
      await _muatInfoLokal();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cache Data Cloud berhasil dihapus')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menghapus cache: $e')));
    }
  }

  Future<void> _lupakanEmail() async {
    await _storage.clearLastEmail();
    await _muatInfoLokal();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Email tersimpan telah dihapus')),
    );
  }

  Future<void> _keluar(BuildContext context) async {
    final auth = context.read<AuthState>();

    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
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

    if (yakin == true) {
      await auth.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profil = context.select<AuthState, UserProfile>((s) => s.profil);

    final inisial = profil.nama.isNotEmpty ? profil.nama[0].toUpperCase() : '?';

    final warna = Theme.of(context).colorScheme;
    final teks = Theme.of(context).textTheme;

    Widget baris(IconData ikon, String isi) =>
        ListTile(leading: Icon(ikon), title: Text(isi.isEmpty ? '-' : isi));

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
        actions: [
          Selector<AuthState, int>(
            selector: (context, s) => s.activities.length,
            builder: (context, count, child) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ActionChip(
                avatar: const Icon(Icons.history, size: 16),
                label: Text('$count'),
                visualDensity: VisualDensity.compact,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryPage()),
                ),
              ),
            ),
          ),
        ],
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

          // FITUR CLOUD DAN AKTIVITAS
          _label(context, 'FITUR CLOUD & AKTIVITAS'),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.cloud_outlined),
                  title: const Text('Data Cloud (REST API)'),
                  subtitle: const Text('Forum & info offline-first'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PostsPage()),
                    );
                    _muatInfoLokal();
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.history),
                  title: const Text('Riwayat Aktivitas'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HistoryPage()),
                  ),
                ),
              ],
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

          // PENYIMPANAN LOKAL SQLITE
          _label(context, 'PENYIMPANAN LOKAL (SQLITE)'),

          Card(
            child: Column(
              children: [
                _baris('Cache Data Cloud', '$_cachedPosts post', warna),
                const Divider(height: 1),
                _baris('Draf menunggu sinkron', '$_pendingDrafts draf', warna),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _hapusCache,
                      child: const Text('Hapus Cache Data Cloud'),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // RINGKASAN DATA
          _label(context, 'RINGKASAN DATA CLOUD FIRESTORE'),

          Card(
            child: Column(
              children: [
                _baris(
                  'Jadwal',
                  '${context.select<StudyState, int>((s) => s.jadwal.length)} jadwal',
                  warna,
                ),
                const Divider(height: 1),
                _baris(
                  'Catatan',
                  '${context.select<StudyState, int>((s) => s.catatan.length)} catatan',
                  warna,
                ),
                const Divider(height: 1),
                _baris(
                  'Tugas',
                  '${context.select<StudyState, int>((s) => s.tugas.length)} tugas',
                  warna,
                ),
              ],
            ),
          ),

          // LOGOUT
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => _keluar(context),
              child: const Text('Keluar'),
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

  Widget _baris(String nama, String nilai, ColorScheme w) => ListTile(
    title: Text(nama),
    trailing: Text(
      nilai,
      style: TextStyle(color: w.primary, fontWeight: FontWeight.bold),
    ),
  );
}
