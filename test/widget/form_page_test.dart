import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyplanner/pages/form_page.dart';

void main() {
  const form = MaterialApp(home: FormPage(judul: 'Tambah', label: ['Judul']));

  testWidgets('form kosong menampilkan Wajib diisi', (tester) async {
    await tester.pumpWidget(form);
    await tester.tap(find.text('Simpan'));
    await tester.pump();
    expect(find.text('Wajib diisi'), findsOneWidget);
  });

  testWidgets('saklar Penting tampil untuk form catatan', (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: FormPage(judul: 'Tambah', label: ['Judul'], penting: false)));
    expect(find.byType(SwitchListTile), findsOneWidget);
  });
}
