import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/screens/delete_account_screen.dart';
import 'package:kottra_app/services/account_service.dart';
import 'package:kottra_app/view_models/delete_account_view_model.dart';

import '../fakes/fake_account_service.dart';

void main() {
  Future<FakeAccountService> pump(
    WidgetTester tester,
    AccountLogin login, {
    String language = 'en',
  }) async {
    final service = FakeAccountService(login);
    final vm = DeleteAccountViewModel(accountService: service);
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DeleteAccountScreen(viewModel: vm),
      ),
    );
    return service;
  }

  final button = find.byType(FilledButton);

  testWidgets('deletes only after confirming', (tester) async {
    final service = await pump(tester, AccountLogin.password);
    await tester.enterText(find.byType(TextField), 'secret');
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(service.calls, isEmpty);

    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete account'));
    await tester.pumpAndSettle();
    expect(service.calls, ['reauthenticate:secret', 'delete', 'signOut']);
    expect(find.text('Your account was deleted.'), findsOneWidget);
  });

  testWidgets('an employee sends a request', (tester) async {
    final service = await pump(tester, AccountLogin.employee);
    service.outcome = AccountDeletion.requested;
    expect(find.byType(TextField), findsNothing);
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Send request'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Request sent'), findsOneWidget);
  });

  testWidgets('tells an only owner which stores to deal with', (tester) async {
    final service = await pump(tester, AccountLogin.google);
    service.deleteError = const OwnsStoreException(['Cafe', 'Bar']);
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete account'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cafe, Bar'), findsOneWidget);
  });

  testWidgets('an Apple login confirms with Apple, not a password', (
    tester,
  ) async {
    await pump(tester, AccountLogin.apple);
    expect(find.textContaining('sign in with Apple again'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('fits a small phone in Khmer', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    await pump(tester, AccountLogin.password, language: 'km');
    expect(tester.takeException(), isNull);
  });
}
