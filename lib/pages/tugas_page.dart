import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tugas.dart';
import '../state/study_state.dart';

class TugasPage extends StatelessWidget {
  const TugasPage({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      Padding(padding: EdgeInsets.only(top: 12), child: Text('Daftar Tugas')),
      Expanded(child: IsiTugas()),
    ],
  );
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
    final daftar = state.tugas.where((t) => t.selesai == _selesai).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        heroTag: 'tambah_tugas',
        onPressed: _buka,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Belum')),
                ButtonSegment(value: true, label: Text('Selesai')),
              ],
              selected: {_selesai},
              onSelectionChanged: (v) => setState(() => _selesai = v.first),
            ),
          ),
          Expanded(
            child: daftar.isEmpty
                ? const Center(child: Text('Belum ada tugas'))
                : ListView.builder(
                    itemCount: daftar.length,
                    itemBuilder: (_, i) {
                      final t = daftar[i];
                      final lewat =
                          !t.selesai && t.tenggat.isBefore(DateTime.now());
                      return Card(
                        child: ListTile(
                          leading: Checkbox(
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
                          title: Text(t.judul),
                          subtitle: Text(
                            '${formatTenggat(t.tenggat)}${lewat ? ' (terlambat)' : ''}',
                            style: lewat
                                ? const TextStyle(color: Colors.red)
                                : null,
                          ),
                          onTap: () => _buka(t),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => state.hapus('tugas', t.id!),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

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
    setState(
      () => _tenggat = DateTime(
        tanggal.year,
        tanggal.month,
        tanggal.day,
        jam.hour,
        jam.minute,
      ),
    );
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
    appBar: AppBar(
      title: Text(widget.lama == null ? 'Tambah Tugas' : 'Ubah Tugas'),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _judul,
            decoration: const InputDecoration(labelText: 'Judul tugas'),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
          ),
          ListTile(
            leading: const Icon(Icons.event),
            title: Text(
              _tenggat == null ? 'Pilih tenggat' : formatTenggat(_tenggat!),
            ),
            onTap: _pilihTenggat,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _simpan, child: const Text('Simpan')),
        ],
      ),
    ),
  );
}
