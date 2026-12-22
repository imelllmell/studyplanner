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

    // 1. Pindah ke mode Daftar
    await tester.tap(find.byKey(const Key('welcome_register')));
    await tester.pumpAndSettle();

    // 2. Isi form & Daftar
    await tester.enterText(find.byKey(const Key('register_name')), 'Budi Santoso');
    await tester.enterText(find.byKey(const Key('register_nim')), '22A0000001');
    await tester.enterText(find.byKey(const Key('register_email')), 'budi@mail.com');
    await tester.enterText(find.byKey(const Key('register_password')), 'Rahasia123');
    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pumpAndSettle();

    // 3. Profil menampilkan hasil registrasi
    expect(find.text('Budi Santoso'), findsOneWidget);

    // 4. Logout & kembali ke LoginPage
    await tester.scrollUntilVisible(find.text('Keluar'), 300);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('welcome_register')), findsOneWidget);
  });
}