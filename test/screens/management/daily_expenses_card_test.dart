import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/models/daily_expenses.dart';
import 'package:kottra_app/screens/management/home/daily_expenses_card.dart';
import 'package:kottra_app/services/store_report_service.dart';
import 'package:kottra_app/view_models/daily_report_view_model.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Future<DailyExpensesReport> Function() load, {
    String language = 'en',
  }) async {
    final vm = DailyReportViewModel<DailyExpensesReport>(
      date: DateTime(2026, 12, 23),
      load: (_) => load(),
    );
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(child: DailyExpensesCard(viewModel: vm)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  const categories = [
    ExpenseCategoryTotal(name: 'Rent', nameKhmer: 'ការជួល', total: 100),
    ExpenseCategoryTotal(name: 'Supplies', nameKhmer: 'សម្ភារៈ', total: 40),
    ExpenseCategoryTotal(name: 'Taxes', nameKhmer: 'ពន្ធ', total: 10),
    ExpenseCategoryTotal(name: 'Ice', nameKhmer: 'Ice', total: 3),
    ExpenseCategoryTotal(name: 'Other', nameKhmer: 'ផ្សេងៗ', total: 2.5),
  ];

  testWidgets('shows the total, top three and the rest', (tester) async {
    await pump(
      tester,
      () async => const DailyExpensesReport(
        day: DailyExpenses(total: 155.5, categories: categories),
        previousDay: DailyExpenses(total: 20),
      ),
    );
    expect(find.text(r'$155.50'), findsOneWidget);
    expect(find.text(r'Previous day: $20.00'), findsOneWidget);
    expect(find.text('Taxes'), findsOneWidget);
    expect(find.text('Ice'), findsNothing);
    expect(find.text('Everything else'), findsOneWidget);
    expect(find.text(r'$5.50'), findsOneWidget);
  });

  testWidgets('a day without expenses shows zero and no rows', (tester) async {
    await pump(
      tester,
      () async => const DailyExpensesReport(
        day: DailyExpenses(),
        previousDay: DailyExpenses(total: 1),
      ),
    );
    expect(find.text(r'$0.00'), findsOneWidget);
    expect(find.byType(Divider), findsNothing);
  });

  testWidgets('fits a narrow phone in Khmer with riel', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(
      tester,
      () async => const DailyExpensesReport(
        currency: 'KHR',
        day: DailyExpenses(
          total: 1234567890,
          categories: [
            ExpenseCategoryTotal(
              name: 'Transportation',
              nameKhmer: 'ការដឹកជញ្ជូន ការដឹកជញ្ជូន ការដឹកជញ្ជូន',
              total: 1234567890,
            ),
          ],
        ),
        previousDay: DailyExpenses(),
      ),
      language: 'km',
    );
    expect(find.text('៛1,234,567,890'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('is hidden when the role may not see expenses', (tester) async {
    await pump(tester, () => throw const ReportAccessDeniedException());
    expect(find.text('Daily expenses'), findsNothing);
    expect(tester.getSize(find.byType(DailyExpensesCard)).height, 0);
  });
}
