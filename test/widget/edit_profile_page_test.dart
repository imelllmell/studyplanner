import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyplanner/pages/edit_profile_page.dart';
import 'package:studyplanner/state/auth_state.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeFirestoreService store;
  late AuthState auth;

  setUp(() async {
    store = FakeFirestoreService();
    auth = makeAuthState(store: store);
    await auth.register('Budi', '22A001', 'budi@mail.com', '123456');
  });

  Future<void> openEdit(WidgetTester tester) async {
    await tester.pumpWidget(
      buildTestApp(home: launcher(const EditProfilePage()), auth: auth),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('menyimpan perubahan profil ke state dan Firestore', (tester) async {
    await openEdit(tester);
    await tester.enterText(find.byKey(const Key('edit_name')), 'Budi Baru');
    await tester.enterText(find.byKey(const Key('edit_age')), '22');
    await tester.tap(find.byKey(const Key('edit_save')));
    await tester.pumpAndSettle();

    expect(auth.profil.nama, 'Budi Baru');
    expect(auth.profil.umur, 22);
    expect(find.byType(EditProfilePage), findsNothing);
  });

  testWidgets('usia di luar rentang ditolak', (tester) async {
    await openEdit(tester);
    await tester.enterText(find.byKey(const Key('edit_age')), '10');
    await tester.tap(find.byKey(const Key('edit_save')));
    await tester.pumpAndSettle();

    expect(find.text('Usia harus antara 17 dan 100'), findsOneWidget);
    expect(find.byType(EditProfilePage), findsOneWidget);
  });
}