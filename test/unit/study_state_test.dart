import 'package:flutter_test/flutter_test.dart';
import 'package:studyplanner/state/study_state.dart';

void main() {
  test('StudyState menyimpan dan menghapus filter hari', () {
    final state = StudyState(pantauAkun: false);
    state.pilihHari('rabu');
    expect(state.hariFilter, 'rabu');
    state.pilihHari(null);
    expect(state.hariFilter, isNull);
  });
}
