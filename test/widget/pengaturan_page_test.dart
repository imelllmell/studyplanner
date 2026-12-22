import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyplanner/pages/pengaturan_page.dart';
import 'package:studyplanner/state/auth_state.dart';
import 'package:studyplanner/state/theme_state.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeAuthService fakeAuth;
  late AuthState auth;

  setUp(() async {
    fakeAuth = FakeAuthService();
    auth = makeAuthState(auth: fakeAuth);
    await auth.register('Budi Santoso', '22A001', 'budi@mail.com', '123456');
  });

  testWidgets('menampilkan data profil dan switch Mode Gelap bekerja',
      (tester) async {
    final storage = FakeSettingsStorage();
    final theme = ThemeState(storage);

    await tester.pumpWidget(
      buildTestApp(home: const PengaturanPage(), auth: auth, theme: theme),
    );
    await tester.pump();

    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('budi@mail.com'), findsOneWidget);

    final saklar = find.byType(SwitchListTile);
    await tester.scrollUntilVisible(saklar, 200);
    await tester.ensureVisible(saklar);
    await tester.pumpAndSettle();

    await tester.tap(saklar);
    await tester.pumpAndSettle();

    expect(theme.isDark, isTrue);
    expect(storage.dark, isTrue);
  });

  testWidgets('dialog Keluar memanggil logout saat dikonfirmasi', (tester) async {
    await tester.pumpWidget(
      buildTestApp(home: const PengaturanPage(), auth: auth),
    );

    final tombolKeluar = find.text('Keluar');
    await tester.scrollUntilVisible(tombolKeluar, 300);
    await tester.ensureVisible(tombolKeluar);
    await tester.pumpAndSettle();

    await tester.tap(tombolKeluar);
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Keluar'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
    await tester.pumpAndSettle();

    expect(fakeAuth.logoutCalls, 1);
    expect(auth.sudahLogin, isFalse);
  });
}