import 'package:flutter/material.dart';
import 'catatan_page.dart';
import 'dashboard_page.dart';
import 'jadwal_page.dart';
import 'pengaturan_page.dart';
import 'tugas_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  static const _judul = ['Dashboard', 'Jadwal', 'Tugas', 'Catatan'];
  static const _halaman = [
    DashboardPage(),
    JadwalPage(),
    TugasPage(),
    CatatanPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_judul[_index]),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PengaturanPage()),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: _halaman),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'Jadwal'),
          BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Tugas'),
          BottomNavigationBarItem(icon: Icon(Icons.note), label: 'Catatan'),
        ],
      ),
    );
  }
}