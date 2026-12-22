import 'package:flutter_test/flutter_test.dart';
import 'package:studyplanner/models/catatan.dart';

void main() {
  test('copyWith mengubah penting dan mempertahankan data lain', () {
    const c = Catatan(id: 1, judul: 'A', isi: 'B', mataKuliah: 'C');
    final baru = c.copyWith(penting: true);
    expect(baru.penting, true);
    expect([baru.id, baru.judul, baru.isi, baru.mataKuliah], [1, 'A', 'B', 'C']);
  });
}
