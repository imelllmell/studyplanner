import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyplanner/state/theme_state.dart';
import '../helpers/fakes.dart';

void main() {
  test('muat membaca preferensi mode gelap', () async {
    final storage = FakeSettingsStorage()..dark = true;
    final theme = ThemeState(storage);
    await theme.muat();
    expect(theme.isDark, isTrue);
    expect(theme.mode, ThemeMode.dark);
  });

  test('ubah mengubah mode, memberi tahu listener, dan menyimpan', () async {
    final storage = FakeSettingsStorage();
    final theme = ThemeState(storage);
    var notified = 0;
    theme.addListener(() => notified++);

    await theme.ubah(true);
    expect(theme.isDark, isTrue);
    expect(notified, 1);
    expect(storage.dark, isTrue);
  });

  test('ubah dengan nilai sama tidak memberi tahu listener', () async {
    final theme = ThemeState(FakeSettingsStorage());
    var notified = 0;
    theme.addListener(() => notified++);
    await theme.ubah(false);
    expect(notified, 0);
  });
}