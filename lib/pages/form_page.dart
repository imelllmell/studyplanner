import 'package:flutter/material.dart';

typedef HasilForm = ({List<String> isian, bool penting});

/// Form bersama untuk catatan dan jadwal.
class FormPage extends StatefulWidget {
  const FormPage(
      {super.key, required this.judul, required this.label, this.awal, this.penting});
  final String judul;
  final List<String> label;
  final List<String>? awal;
  final bool? penting; // null = tanpa saklar "Penting"

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _form = GlobalKey<FormState>();
  late final _input = [
    for (var i = 0; i < widget.label.length; i++)
      TextEditingController(text: widget.awal?[i])
  ];
  late bool _penting = widget.penting ?? false;

  @override
  void dispose() {
    for (final c in _input) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.judul)),
        body: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              for (var i = 0; i < _input.length; i++)
                TextFormField(
                  controller: _input[i],
                  decoration: InputDecoration(labelText: widget.label[i]),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
                ),
              if (widget.penting != null)
                SwitchListTile(
                  title: const Text('Penting'),
                  value: _penting,
                  onChanged: (v) => setState(() => _penting = v),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  if (!_form.currentState!.validate()) return;
                  Navigator.pop<HasilForm>(context, (
                    isian: [for (final c in _input) c.text.trim()],
                    penting: _penting,
                  ));
                },
                child: const Text('Simpan'),
              ),
            ]),
          ),
        ),
      );
}
