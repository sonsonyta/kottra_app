import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/models/daily_sales.dart';
import 'package:kottra_app/screens/management/home/daily_sales_card.dart';
import 'package:kottra_app/view_models/daily_report_view_model.dart';

void main() {
  /// What the next load returns; null means it fails.
  DailySalesReport? report;
  setUp(() => report = null);

  Future<void> pump(WidgetTester tester, {String language = 'en'}) async {
    final vm = DailyReportViewModel<DailySalesReport>(
      date: DateTime(2026, 12, 23),
      load: (_) async => report ?? (throw Exception('offline')),
    );
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: DailySalesCard(viewModel: vm)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the day in dollars', (tester) async {
    report = const DailySalesReport(
      day: DailySales(gross: 1300, discount: 65.5, net: 1234.5, bills: 42),
      previousDay: DailySales(net: 980),
    );
    await pump(tester);
    expect(find.text(r'$1,234.50'), findsOneWidget);
    expect(find.text(r'Previous day: $980.00'), findsOneWidget);
    expect(find.text(r'$1,300.00'), findsOneWidget);
    expect(find.text(r'$65.50'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('splits net sales into paid and unpaid', (tester) async {
    report = const DailySalesReport(
      day: DailySales(gross: 1300, net: 1234.5, unpaid: 84.5, bills: 42),
      previousDay: DailySales(),
    );
    await pump(tester);
    expect(find.text('Paid'), findsOneWidget);
    expect(find.text(r'$1,150.00'), findsOneWidget);
    expect(find.text('Unpaid'), findsOneWidget);
    expect(find.text(r'$84.50'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('leaves paid and unpaid out when unknown', (tester) async {
    report = const DailySalesReport(
      day: DailySales(net: 10, bills: 42),
      previousDay: DailySales(),
    );
    await pump(tester);
    expect(find.text('Paid'), findsNothing);
    expect(find.text('Unpaid'), findsNothing);
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('large riel amounts fit a narrow phone in Khmer', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    report = const DailySalesReport(
      day: DailySales(
        gross: 1234567890,
        discount: 123456789,
        net: 1111111101,
        unpaid: 111111101,
        bills: 12345,
      ),
      previousDay: DailySales(net: 987654321),
      currency: 'KHR',
    );
    await pump(tester, language: 'km');
    expect(find.text('៛1,111,111,101'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed load says so, and refresh retries', (tester) async {
    await pump(tester);
    expect(find.text("Couldn't load sales. Try again."), findsOneWidget);

    report = const DailySalesReport(
      day: DailySales(net: 5),
      previousDay: DailySales(),
    );
    await tester.tap(find.byTooltip('Refresh sales'));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load sales. Try again."), findsNothing);
    expect(find.text(r'$5.00'), findsOneWidget);
  });
}
