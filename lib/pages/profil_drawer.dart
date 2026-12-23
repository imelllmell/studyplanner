import 'tugas_dosen_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/auth_state.dart';
import '../state/theme_state.dart';
import '../storage/database_helper.dart';
import 'history_page.dart';
import 'posts_page.dart';
import 'referensi_page.dart';
const biru = Color.fromARGB(255, 103, 132, 236);

class ProfilDrawer extends StatelessWidget {
  const ProfilDrawer({super.key});

  Widget _menu(
    BuildContext context,
    IconData ikon,
    String judul,
    Widget tujuan,
  ) {
    return ListTile(
      leading: Icon(ikon),
      title: Text(judul),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => tujuan),
        );
      },
    );
  }

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthState>();

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah kamu yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (konfirmasi == true && context.mounted) {
      Navigator.pop(context);
      await auth.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final theme = context.watch<ThemeState>();

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
               color: biru,
                   ),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                '${auth.profil.nama}\n'
                '${auth.profil.nim} | ${auth.profil.email}',
                style: const TextStyle(
                  color: Colors.white,
                  height: 1.6,
                ),
              ),
            ),
          ),

          // DATA CLOUD
          _menu(
            context,
            Icons.cloud,
            'Data Cloud',
            const PostsPage(),
          ),

          // TUGAS DARI DOSEN (/todos)
          _menu(
            context,
            Icons.assignment,
            'Tugas dari Dosen',
            const TugasDosenPage(),
          ),

          // RIWAYAT AKTIVITAS
          _menu(
            context,
            Icons.history,
            'Riwayat Aktivitas',
            const HistoryPage(),
          ),

          // PENYIMPANAN LOKAL
          _menu(
            context,
            Icons.storage,
            'Penyimpanan Lokal',
            const PenyimpananLokalPage(),
          ),

          // REFERENSI
          _menu(
            context,
            Icons.menu_book,
            'Referensi',
            const ReferensiPage(),
          ),

          const Divider(),

          // MODE GELAP
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text('Mode Gelap'),
            subtitle: const Text('Aktifkan tampilan gelap'),
            value: theme.gelap,
            onChanged: (nilai) {
              context.read<ThemeState>().ubah(nilai);
            },
          ),

          const Divider(),

          // LOGOUT
          ListTile(
            leading: const Icon(
              Icons.logout,
              color: Colors.red,
            ),
            title: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () {
              _logout(context);
            },
          ),
        ],
      ),
    );
  }
}

class PenyimpananLokalPage extends StatefulWidget {
  const PenyimpananLokalPage({super.key});

  @override
  State<PenyimpananLokalPage> createState() =>
      _PenyimpananLokalPageState();
}

class _PenyimpananLokalPageState
    extends State<PenyimpananLokalPage> {
  final _db = DatabaseHelper.instance;

  late Future<int> _cachedPosts;
  late Future<int> _pendingDrafts;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  void _muatData() {
    _cachedPosts = _db.countCachedPosts();
    _pendingDrafts = _db.countPendingDrafts();
  }

  Future<void> _hapusCache() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Cache'),
        content: const Text(
          'Hapus cache Data Cloud yang tersimpan di perangkat? '
          'Jadwal, catatan, tugas, dan draft tidak ikut dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await _db.clearCachedPosts();

      if (!mounted) return;

      setState(_muatData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cache Data Cloud berhasil dihapus'),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menghapus cache'),
        ),
      );
    }
  }

  Widget _infoLokal({
    required IconData ikon,
    required String judul,
    required Future<int> jumlah,
    required String satuan,
  }) {
    return FutureBuilder<int>(
      future: jumlah,
      builder: (context, snapshot) {
        return ListTile(
          leading: Icon(ikon, color: biru),
          title: Text(judul),
          subtitle: Text(
            snapshot.hasError
                ? 'Gagal memuat data'
                : '${snapshot.data ?? 0} $satuan',
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Penyimpanan Lokal'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Informasi data yang tersimpan secara lokal '
                'di perangkat menggunakan SQLite.',
              ),
            ),
          ),

          _infoLokal(
            ikon: Icons.cloud_download,
            judul: 'Cache Data Cloud',
            jumlah: _cachedPosts,
            satuan: 'data tersimpan',
          ),

          _infoLokal(
            ikon: Icons.edit_note,
            judul: 'Draft Tertunda',
            jumlah: _pendingDrafts,
            satuan: 'draft tersimpan',
          ),

          const Divider(),

          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Informasi'),
            subtitle: Text(
              'Menghapus cache tidak menghapus data utama '
              'Jadwal, Catatan, dan Tugas.',
            ),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: _hapusCache,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Hapus Cache Data Cloud'),
          ),
        ],
      ),
    );
  }
}
