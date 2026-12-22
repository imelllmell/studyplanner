import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/auth_state.dart';
import '../state/study_state.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, this.onBuka});

  /// Pindah menu: 1 Jadwal, 2 Tugas, 3 Catatan.
  final void Function(int)? onBuka;

  static const _biru = Color.fromARGB(255, 145, 179, 237);
  static const _navy = Color(0xFF10294D);
  static const _hari = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
  ];
  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  @override
  Widget build(BuildContext context) {
    final nama = context.watch<AuthState>().nama;
    final data = context.watch<StudyState>();

    final kini = DateTime.now();
    final hariIni = DateTime(kini.year, kini.month, kini.day);
    final namaHari = _hari[kini.weekday - 1];

    final jadwal = data.jadwal
        .where((j) => j.hari.toLowerCase() == namaHari.toLowerCase())
        .toList();
    final belum = data.tugas.where((t) => !t.selesai).toList();
    final penting = data.catatan.where((c) => c.penting).toList();
    final selesai = data.tugas.length - belum.length;
    final progres = data.tugas.isEmpty ? 0.0 : selesai / data.tugas.length;

    return ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 24),
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _biru,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$namaHari, ${kini.day} ${_bulan[kini.month - 1]} ${kini.year}',
                style: const TextStyle(color: _navy),
              ),
              const SizedBox(height: 4),
              Text(
                'Halo, $nama',
                style: const TextStyle(
                  color: _navy,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              LinearProgressIndicator(
                value: progres,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
                color: _navy,
                backgroundColor: Colors.white,
              ),
              const SizedBox(height: 8),
              Text(
                data.tugas.isEmpty
                    ? 'Belum ada tugas. Tambahkan lewat menu Tugas.'
                    : '$selesai dari ${data.tugas.length} tugas selesai',
                style: const TextStyle(color: _navy),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              _angka(context, Icons.calendar_month, 'Kuliah', jadwal.length, 1),
              _angka(context, Icons.task_alt, 'Tugas aktif', belum.length, 2),
              _angka(context, Icons.description, 'Catatan',
                  data.catatan.length, 3),
            ],
          ),
        ),
        _judul(context, 'Jadwal hari ini'),
        if (jadwal.isEmpty)
          _item(Icons.weekend_outlined, _biru, 'Tidak ada kuliah hari ini',
              'Ketuk untuk lihat jadwal', 1),
        for (final j in jadwal)
          _item(Icons.schedule, _biru, j.mataKuliah,
              '${j.jam}, ruang ${j.ruang}', 1),
        _judul(context, 'Tenggat terdekat'),
        if (belum.isEmpty)
          _item(Icons.celebration_outlined, _biru, 'Tidak ada tugas tertunda',
              'Ketuk untuk lihat tugas', 2),
        for (final t in belum.take(3))
          _item(
            Icons.assignment_outlined,
            t.tenggat.isBefore(hariIni) ? Colors.redAccent : _biru,
            t.judul,
            '${t.tenggat.day} ${_bulan[t.tenggat.month - 1]}'
            '${t.tenggat.isBefore(hariIni) ? ', terlambat' : ''}',
            2,
          ),
        _judul(context, 'Catatan penting'),
        if (penting.isEmpty)
          _item(Icons.star_outline, _biru, 'Belum ada catatan penting',
              'Ketuk untuk lihat catatan', 3),
        for (final c in penting.take(3))
          _item(Icons.star, Colors.amber, c.judul, c.mataKuliah, 3),
      ],
    );
  }

  Widget _angka(BuildContext context, IconData ikon, String label, int nilai,
          int menu) =>
      Expanded(
        child: Card(
          margin: const EdgeInsets.all(6),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onBuka?.call(menu),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
              child: Column(
                children: [
                  Icon(ikon, color: _biru),
                  const SizedBox(height: 6),
                  Text('$nilai',
                      style: Theme.of(context).textTheme.headlineSmall),
                  Text(label, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _judul(BuildContext context, String teks) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
        child: Text(
          teks,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      );

  Widget _item(
          IconData ikon, Color warna, String judul, String info, int menu) =>
      Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: () => onBuka?.call(menu),
          leading: CircleAvatar(
            backgroundColor: warna,
            foregroundColor: _navy,
            child: Icon(ikon),
          ),
          title: Text(judul),
          subtitle: Text(info),
          trailing: const Icon(Icons.chevron_right),
        ),
      );
}