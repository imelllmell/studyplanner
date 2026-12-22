import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyplanner/models/catatan.dart';
import 'package:studyplanner/models/jadwal.dart';
import 'package:studyplanner/state/study_state.dart';
import 'package:studyplanner/state/theme_state.dart';
import '../helpers/fakes.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Catatan.toMap menyimpan penting sebagai 1', () {
    const c = Catatan(judul: 'A', isi: 'B', mataKuliah: 'C', penting: true);
    expect(c.toMap()['penting'], 1);
  });

  test('Catatan.fromMap membaca data SQLite', () {
    final c = Catatan.fromMap(
      {'id': 1, 'judul': 'A', 'isi': 'B', 'mata_kuliah': 'C', 'penting': 0},
    );
    expect(c.mataKuliah, 'C');
    expect(c.penting, false);
  });

  test('Jadwal tetap sama setelah toMap dan fromMap', () {
    const j = Jadwal(
      id: 2,
      mataKuliah: 'Mobile',
      hari: 'Rabu',
      jam: '09.00',
      ruang: '201',
    );
    expect(Jadwal.fromMap(j.toMap()).toMap(), j.toMap());
  });

  test('StudyState menyimpan mata kuliah terakhir', () async {
    final study = StudyState(
      auth: FakeAuthService(),
      store: FakeFirestoreService(),
    );
    await study.pilihFilter('Mobile');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('matkul_terakhir'), 'Mobile');
  });

  test('ThemeState awalnya terang', () {
    expect(ThemeState(FakeSettingsStorage()).gelap, false);
  });

  test('ThemeState memuat pilihan tema gelap', () async {
    final storage = FakeSettingsStorage();
    await ThemeState(storage).ubah(true);
    final state = ThemeState(storage);
    await state.muat();
    expect(state.gelap, true);
  });
}