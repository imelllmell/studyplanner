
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

    await auth.register(
      'Budi Santoso',
      '22A001',
      'budi@mail.com',
      '123456',
    );
  });

  testWidgets(
    'menampilkan data profil dan switch Mode Gelap bekerja dari Drawer',
    (tester) async {
      final storage = FakeSettingsStorage();
      final theme = ThemeState(storage);

      await tester.pumpWidget(
        buildTestApp(
          home: const PengaturanPage(),
          auth: auth,
          theme: theme,
        ),
      );

      await tester.pumpAndSettle();

      // Memastikan informasi profil tampil.
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text('budi@mail.com'), findsOneWidget);

      // Membuka Drawer.
      await tester.tap(
        find.byTooltip('Open navigation menu'),
      );

      await tester.pumpAndSettle();

      // Memastikan menu Mode Gelap tersedia di Drawer.
      expect(find.text('Mode Gelap'), findsOneWidget);

      final saklar = find.byType(SwitchListTile);
      expect(saklar, findsOneWidget);

      // Mengaktifkan Mode Gelap.
      await tester.tap(saklar);
      await tester.pumpAndSettle();

      // Memastikan perubahan tema tersimpan.
      expect(theme.isDark, isTrue);
      expect(storage.dark, isTrue);
    },
  );

  testWidgets(
    'dialog Logout memanggil logout saat dikonfirmasi dari Drawer',
    (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          home: const PengaturanPage(),
          auth: auth,
        ),
      );

      await tester.pumpAndSettle();

      // Membuka Drawer.
      await tester.tap(
        find.byTooltip('Open navigation menu'),
      );

      await tester.pumpAndSettle();

      // Memilih Logout.
      await tester.tap(
        find.widgetWithText(ListTile, 'Logout'),
      );

      await tester.pumpAndSettle();

      // Memastikan dialog konfirmasi muncul.
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Logout'),
        ),
        findsNWidgets(2),
      );

      expect(
        find.text('Apakah kamu yakin ingin keluar dari akun?'),
        findsOneWidget,
      );

      // Mengonfirmasi Logout.
      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Logout'),
      );

      await tester.pumpAndSettle();

      // Memastikan logout dipanggil.
      expect(fakeAuth.logoutCalls, 1);
      expect(auth.sudahLogin, isFalse);
    },
  );
}
