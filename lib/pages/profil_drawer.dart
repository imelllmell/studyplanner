import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/todo_service.dart';
import '../state/auth_state.dart';
import '../state/theme_state.dart';

const biru = Color.fromARGB(255, 155, 156, 217);

class ProfilDrawer extends StatelessWidget {
  const ProfilDrawer({super.key});

  Widget _menu(
    BuildContext context,
    IconData ikon,
    String judul,
    Widget tujuan,
  ) => ListTile(
    leading: Icon(ikon),
    title: Text(judul),
    onTap: () {
      final nav = Navigator.of(context);
      nav.pop();
      nav.push(MaterialPageRoute(builder: (_) => tujuan));
    },
  );

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final nama = auth.profil.nama;
    final nim = auth.profil.nim;
    final email = auth.profil.email;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color.fromARGB(255, 158, 149, 251),
            ),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                '$nama\n$nim | $email',
                style: const TextStyle(color: Colors.white, height: 1.6),
              ),
            ),
          ),
          _menu(
            context,
            Icons.history,
            'Riwayat Aktivitas',
            const RiwayatPage(),
          ),
          _menu(context, Icons.cloud, 'Data Cloud', const DataCloudPage()),
          _menu(context, Icons.settings, 'Pengaturan', const SetelanPage()),
        ],
      ),
    );
  }
}

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Riwayat Aktivitas')),
    body: FutureBuilder(
      future: Riwayat.semua(),
      builder: (_, s) {
        if (!s.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (s.data!.isEmpty) {
          return const Center(child: Text('Belum ada aktivitas'));
        }

        return ListView(
          children: [
            for (final baris in s.data!)
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(baris.split('|').first),
                subtitle: Text(baris.split('|').last),
              ),
          ],
        );
      },
    ),
  );
}

class DataCloudPage extends StatefulWidget {
  const DataCloudPage({super.key});

  @override
  State<DataCloudPage> createState() => _DataCloudPageState();
}

class _DataCloudPageState extends State<DataCloudPage> {
  final _service = TodoService();
  final _judul = TextEditingController();
  late Future<List<Todo>> _data = _service.ambil();

  @override
  void dispose() {
    _judul.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    final judul = _judul.text.trim();
    if (judul.isEmpty) return;

    final pesan = ScaffoldMessenger.of(context);

    try {
      final hasil = await _service.kirim(judul);
      await Riwayat.catat('Kirim tugas ke API: $judul');

      if (mounted) _judul.clear();

      pesan.showSnackBar(
        SnackBar(content: Text('Terkirim (simulasi), id ${hasil.id}')),
      );
    } catch (_) {
      pesan.showSnackBar(
        const SnackBar(content: Text('Gagal mengirim, cek internet')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Data Cloud')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _judul,
            decoration: InputDecoration(
              labelText: 'Tugas baru',
              suffixIcon: IconButton(
                icon: const Icon(Icons.send),
                onPressed: _kirim,
              ),
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Todo>>(
            future: _data,
            builder: (_, s) {
              if (s.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }

              if (s.hasError) {
                return Center(
                  child: TextButton(
                    onPressed: () => setState(() {
                      _data = _service.ambil();
                    }),
                    child: const Text('Gagal memuat. Coba lagi'),
                  ),
                );
              }

              final daftar = s.data!;

              if (daftar.isEmpty) {
                return const Center(child: Text('Belum ada data'));
              }

              return ListView.builder(
                itemCount: daftar.length,
                itemBuilder: (_, i) => ListTile(
                  leading: Icon(
                    daftar[i].completed
                        ? Icons.check_circle
                        : Icons.circle_outlined,
                  ),
                  title: Text(daftar[i].title),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

class SetelanPage extends StatefulWidget {
  const SetelanPage({super.key});

  @override
  State<SetelanPage> createState() => _SetelanPageState();
}

class _SetelanPageState extends State<SetelanPage> {
  final _service = TodoService();

  @override
  Widget build(BuildContext context) {
    final email = context.watch<AuthState>().profil.email;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Mode Gelap'),
            subtitle: const Text('Nilai disimpan pada perangkat'),
            value: context.watch<ThemeState>().gelap,
            onChanged: context.read<ThemeState>().ubah,
          ),
          const Divider(),
          FutureBuilder<int>(
            future: _service.jumlahCache(),
            builder: (_, s) => ListTile(
              leading: const Icon(Icons.storage),
              title: const Text('Cache Data Cloud'),
              subtitle: Text('${s.data ?? 0} tugas tersimpan'),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Email akun'),
            subtitle: Text(email),
          ),
          OutlinedButton(
            onPressed: () async {
              await _service.hapusCache();
              if (mounted) setState(() {});
            },
            child: const Text('Hapus Cache Data Cloud'),
          ),
        ],
      ),
    );
  }
}
