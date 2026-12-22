import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyplanner/pages/komponen.dart';

Widget _halamanDialog(void Function(bool?) hasil) => MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: ElevatedButton(
            onPressed: () async => hasil(await konfirmasiHapus(context, 'Mobile')),
            child: const Text('buka'),
          ),
        ),
      ),
    );

void main() {
  testWidgets('KosongView menampilkan ikon dan teks', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: KosongView(ikon: Icons.event_busy, teks: 'Belum ada jadwal'),
      ),
    ));
    expect(find.text('Belum ada jadwal'), findsOneWidget);
    expect(find.byIcon(Icons.event_busy), findsOneWidget);
  });

  testWidgets('konfirmasiHapus mengembalikan true saat Hapus ditekan',
      (tester) async {
    bool? hasil;
    await tester.pumpWidget(_halamanDialog((v) => hasil = v));
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    expect(find.text('"Mobile" akan dihapus.'), findsOneWidget);
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(hasil, true);
  });

  testWidgets('konfirmasiHapus mengembalikan false saat Batal ditekan',
      (tester) async {
    bool? hasil;
    await tester.pumpWidget(_halamanDialog((v) => hasil = v));
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(hasil, false);
  });
}
