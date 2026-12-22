import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tugas.dart';
import '../state/study_state.dart';

const Color biru = Color(0xFF5B83E8);
const Color biruMuda = Color(0xFFEAF0FF);
const Color latar = Color(0xFFF3F6FF);

class TugasPage extends StatelessWidget {
  const TugasPage({super.key});

  @override
  Widget build(BuildContext context) => const IsiTugas();
}

String formatTenggat(DateTime t) {
  String dua(int n) => n.toString().padLeft(2, '0');
  return '${dua(t.day)}/${dua(t.month)}/${t.year} ${dua(t.hour)}:${dua(t.minute)}';
}

class IsiTugas extends StatefulWidget {
  const IsiTugas({super.key});

  @override
  State<IsiTugas> createState() => _IsiTugasState();
}

class _IsiTugasState extends State<IsiTugas> {
  bool _selesai = false;
  String _pencarian = '';
  String _filter = 'Semua';

  Future<void> _buka([Tugas? lama]) async {
    final state = context.read<StudyState>();

    final hasil = await Navigator.push<Tugas>(
      context,
      MaterialPageRoute(builder: (_) => FormTugasPage(lama: lama)),
    );

    if (hasil != null) await state.simpanTugas(hasil);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudyState>();

    final daftar = state.tugas.where((t) {
      if (t.selesai != _selesai) return false;

      if (!t.judul.toLowerCase().contains(_pencarian.toLowerCase())) {
        return false;
      }

      if (_filter == 'Terlambat' &&
          (t.selesai || !t.tenggat.isBefore(DateTime.now()))) {
        return false;
      }

      if (_filter == 'Mendatang' &&
          (t.selesai || t.tenggat.isBefore(DateTime.now()))) {
        return false;
      }

      return true;
    }).toList();

    return Scaffold(
      backgroundColor: latar,

      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'tambah_tugas',
        backgroundColor: biru,
        foregroundColor: Colors.white,
        elevation: 5,
        onPressed: _buka,
        icon: const Icon(Icons.add),
        label: const Text(
          'Tambah',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            // HEADER MOTIVASI
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE4ECFF), Color(0xFFF9FAFF)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFDCE5FF)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Halo! 👋',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF263653),
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Tetap semangat! Kerjakan tugas '
                            'tepat waktu dan raih hasil terbaikmu.',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: Color(0xFF596579),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.assignment_turned_in_rounded,
                      size: 76,
                      color: biru,
                    ),
                  ],
                ),
              ),
            ),

            // JUDUL
            const Padding(
              padding: EdgeInsets.only(top: 12, bottom: 14),
              child: Text(
                'Daftar Tugas',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF263653),
                ),
              ),
            ),

            // TAB BELUM DAN SELESAI
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: const Color(0xFFD8E0F2)),
                ),
                child: Row(
                  children: [
                    _tabTugas('Belum', false),
                    _tabTugas('Selesai', true),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // PENCARIAN DAN FILTER
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (v) {
                        setState(() => _pencarian = v);
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari tugas...',
                        prefixIcon: const Icon(Icons.search),
                        border: InputBorder.none,
                        filled: true,
                        fillColor: const Color(0xFFF8F9FD),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: biru),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  PopupMenuButton<String>(
                    onSelected: (v) {
                      setState(() => _filter = v);
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'Semua', child: Text('Semua Tugas')),
                      PopupMenuItem(
                        value: 'Terlambat',
                        child: Text('Terlambat'),
                      ),
                      PopupMenuItem(
                        value: 'Mendatang',
                        child: Text('Mendatang'),
                      ),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: biruMuda,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.tune, color: biru, size: 19),
                          SizedBox(width: 5),
                          Text(
                            'Filter',
                            style: TextStyle(
                              color: biru,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // DAFTAR TUGAS
            Expanded(
              child: daftar.isEmpty
                  ? _tampilanKosong()
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                      itemCount: daftar.length,
                      itemBuilder: (_, i) {
                        final t = daftar[i];

                        final lewat =
                            !t.selesai && t.tenggat.isBefore(DateTime.now());

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            leading: Checkbox(
                              activeColor: biru,
                              value: t.selesai,
                              onChanged: (v) => state.simpanTugas(
                                Tugas(
                                  id: t.id,
                                  judul: t.judul,
                                  tenggat: t.tenggat,
                                  selesai: v ?? false,
                                ),
                              ),
                            ),
                            title: Text(
                              t.judul,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                decoration: t.selesai
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 7),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 15,
                                    color: lewat ? Colors.red : biru,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      '${formatTenggat(t.tenggat)}'
                                      '${lewat ? ' (Terlambat)' : ''}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: lewat
                                            ? Colors.red
                                            : Colors.grey[600],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            onTap: () => _buka(t),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                              ),
                              onPressed: () => state.hapus('tugas', t.id!),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // TAB BELUM DAN SELESAI
  Widget _tabTugas(String label, bool nilai) {
    final aktif = _selesai == nilai;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selesai = nilai);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: aktif ? biruMuda : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (aktif) ...[
                const Icon(Icons.check_circle_outline, color: biru, size: 19),
                const SizedBox(width: 7),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: aktif ? biru : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TAMPILAN KOSONG
  Widget _tampilanKosong() {
    final judul = _pencarian.isNotEmpty
        ? 'Tugas tidak ditemukan'
        : _selesai
        ? 'Belum ada tugas selesai'
        : 'Belum ada tugas';

    final deskripsi = _pencarian.isNotEmpty
        ? 'Coba gunakan kata kunci lainnya.'
        : _selesai
        ? 'Tugas yang sudah selesai akan muncul di sini.'
        : 'Tugas yang belum kamu kerjakan akan muncul di sini.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: biru.withValues(alpha: 0.08),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Icon(
                _selesai ? Icons.task_alt_rounded : Icons.inventory_2_rounded,
                size: 75,
                color: biru,
              ),
            ),
            const SizedBox(height: 25),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF263653),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              deskripsi,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Colors.black54,
              ),
            ),
            if (!_selesai && _pencarian.isEmpty) ...[
              const SizedBox(height: 25),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: biruMuda,
                  foregroundColor: biru,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 25,
                    vertical: 15,
                  ),
                ),
                onPressed: _buka,
                icon: const Icon(Icons.add),
                label: const Text('Tambah Tugas'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// FORM TAMBAH DAN UBAH TUGAS

class FormTugasPage extends StatefulWidget {
  const FormTugasPage({super.key, this.lama});

  final Tugas? lama;

  @override
  State<FormTugasPage> createState() => _FormTugasPageState();
}

class _FormTugasPageState extends State<FormTugasPage> {
  final _form = GlobalKey<FormState>();

  late final _judul = TextEditingController(text: widget.lama?.judul);

  late DateTime? _tenggat = widget.lama?.tenggat;

  @override
  void dispose() {
    _judul.dispose();
    super.dispose();
  }

  Future<void> _pilihTenggat() async {
    final awal = _tenggat ?? DateTime.now();

    final tanggal = await showDatePicker(
      context: context,
      initialDate: awal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (tanggal == null || !mounted) return;

    final jam = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(awal),
    );

    if (jam == null || !mounted) return;

    setState(() {
      _tenggat = DateTime(
        tanggal.year,
        tanggal.month,
        tanggal.day,
        jam.hour,
        jam.minute,
      );
    });
  }

  void _simpan() {
    if (!_form.currentState!.validate()) return;

    if (_tenggat == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pilih tenggat dulu')));
      return;
    }

    Navigator.pop(
      context,
      Tugas(
        id: widget.lama?.id,
        judul: _judul.text.trim(),
        tenggat: _tenggat!,
        selesai: widget.lama?.selesai ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: latar,
    appBar: AppBar(
      backgroundColor: latar,
      title: Text(widget.lama == null ? 'Tambah Tugas' : 'Ubah Tugas'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _judul,
            decoration: InputDecoration(
              labelText: 'Judul tugas',
              prefixIcon: const Icon(Icons.assignment_outlined),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(Icons.event, color: biru),
              title: Text(
                _tenggat == null ? 'Pilih tenggat' : formatTenggat(_tenggat!),
              ),
              subtitle: const Text('Tanggal dan waktu pengumpulan'),
              trailing: const Icon(Icons.calendar_month),
              onTap: _pilihTenggat,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: biru,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: _simpan,
              icon: const Icon(Icons.save_outlined),
              label: const Text(
                'Simpan Tugas',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
