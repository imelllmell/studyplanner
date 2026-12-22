import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/study_state.dart';
import 'catatan_page.dart';
import 'dashboard_page.dart';
import 'jadwal_page.dart';
import 'komponen.dart';
import 'pengaturan_page.dart';
import 'tugas_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  static const _judul = [
    'Dashboard',
    'Jadwal Kuliah',
    'Tugas',
    'Catatan Kuliah',
    'Profil',
  ];

  void _buka(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final belum = context
        .select<StudyState, int>((s) => s.tugas.where((t) => !t.selesai).length);
    return Scaffold(
      // Halaman Profil sudah punya judul sendiri.
      appBar: _index == 4 ? null : headerBar(context, _judul[_index]),
      body: IndexedStack(
        index: _index,
        children: [
          DashboardPage(onBuka: _buka),
          const JadwalPage(),
          const TugasPage(),
          const CatatanPage(),
          const PengaturanPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _buka,
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Dashboard'),
          const NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Jadwal'),
          NavigationDestination(
              icon: Badge(
                  isLabelVisible: belum > 0,
                  label: Text('$belum'),
                  child: const Icon(Icons.task_alt_outlined)),
              selectedIcon: Badge(
                  isLabelVisible: belum > 0,
                  label: Text('$belum'),
                  child: const Icon(Icons.task_alt)),
              label: 'Tugas'),
          const NavigationDestination(
              icon: Icon(Icons.description_outlined),
              selectedIcon: Icon(Icons.description),
              label: 'Catatan'),
          const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil'),
        ],
      ),
    );
  }
}