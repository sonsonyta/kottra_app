import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/screens/no_store_view.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    String email = 'dara@example.com',
    String language = 'en',
    VoidCallback? onCheckAgain,
    VoidCallback? onLogout,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: NoStoreView(
            name: 'Dara',
            email: email,
            onCheckAgain: onCheckAgain ?? () {},
            onLogout: onLogout ?? () {},
          ),
        ),
      ),
    );
  }

  testWidgets('copies the email to send to the owner', (tester) async {
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await pump(tester);
    expect(find.text('Welcome, Dara'), findsOneWidget);
    await tester.tap(find.byTooltip('Copy email'));
    await tester.pump();
    expect(copied, 'dara@example.com');
    expect(find.text('Email copied'), findsOneWidget);
  });

  testWidgets('checks again and signs out', (tester) async {
    var checks = 0;
    var logouts = 0;
    await pump(
      tester,
      onCheckAgain: () => checks++,
      onLogout: () => logouts++,
    );
    await tester.tap(find.text('Check again'));
    await tester.tap(find.text('Logout'));
    expect((checks, logouts), (1, 1));
  });

  testWidgets('without an email, there is nothing to copy', (tester) async {
    await pump(tester, email: '');
    expect(find.byTooltip('Copy email'), findsNothing);
    expect(find.textContaining('Ask a store owner'), findsOneWidget);
  });

  testWidgets('fits a small phone in Khmer with a long email', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    await pump(
      tester,
      language: 'km',
      email: 'a.very.long.address.for.someone@subdomain.example.com',
    );
    expect(tester.takeException(), isNull);
    expect(find.text('ពិនិត្យម្តងទៀត'), findsOneWidget);
  });
}
