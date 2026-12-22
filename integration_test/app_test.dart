import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyplanner/pages/login_page.dart';
import 'package:studyplanner/pages/pengaturan_page.dart';
import 'package:studyplanner/state/auth_state.dart';
import 'package:studyplanner/state/study_state.dart';
import 'package:studyplanner/state/theme_state.dart';
import '../test/helpers/fakes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('alur registrasi, Profil, dan logout berjalan end-to-end',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final auth = makeAuthState();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(
            value: ThemeState(FakeSettingsStorage()),
          ),
          ChangeNotifierProvider.value(
            value: StudyState(
              auth: FakeAuthService(),
              store: FakeFirestoreService(),
            ),
          ),
        ],
        child: MaterialApp(
          home: Consumer<AuthState>(
            builder: (context, state, child) =>
                state.sudahLogin ? const PengaturanPage() : const LoginPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tekan(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    // 1. Pindah ke mode Daftar
    await tekan(find.text('Belum punya akun? Daftar'));

    // 2. Isi form: urutan kolom Nama, NIM, Email, Kata sandi
    final kolom = find.byType(TextFormField);
    await tester.enterText(kolom.at(0), 'Budi Santoso');
    await tester.enterText(kolom.at(1), '22A0000001');
    await tester.enterText(kolom.at(2), 'budi@mail.com');
    await tester.enterText(kolom.at(3), 'Rahasia123');
    await tekan(find.widgetWithText(FilledButton, 'Daftar'));

    // 3. Halaman Pengaturan menampilkan nama
    expect(find.text('Budi Santoso'), findsOneWidget);

    // 4. Buka menu samping, lalu logout
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tekan(find.text('Keluar'));

    // Tekan tombol konfirmasi jika ada dialog
        // 4. Buka menu samping, gulir ke Logout, lalu konfirmasi
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Logout'),
      200,
      scrollable: find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      ),
    );
    await tekan(find.text('Logout'));
    await tekan(find.widgetWithText(ElevatedButton, 'Logout'));

    expect(find.text('Belum punya akun? Daftar'), findsOneWidget);
  });
}