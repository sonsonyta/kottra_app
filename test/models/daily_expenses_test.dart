import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/models/daily_expenses.dart';

void main() {
  DailyExpensesReport parse(Map<String, dynamic> map) =>
      DailyExpensesReport.fromMap(
        map,
        dayKey: '2026-12-23',
        previousDayKey: '2026-12-22',
      );

  test('picks the day, the day before and the categories', () {
    final report = parse({
      'baseCurrency': 'KHR',
      'days': [
        {'date': '2026-12-22', 'total': 7},
        {
          'date': '2026-12-23',
          'total': 30.5,
          'categories': [
            {'category': 'Rent', 'categoryKH': 'ការជួល', 'total': 20},
            {'category': 'Ice', 'categoryKH': '', 'total': 10.5},
          ],
        },
      ],
    });
    expect(report.currency, 'KHR');
    expect(report.previousDay.total, 7);
    expect(report.day.total, 30.5);
    expect(report.day.categories.first.nameKhmer, 'ការជួល');
    expect(report.day.categories.last.nameKhmer, 'Ice');
  });

  test('days without expenses and junk count as zero', () {
    final report = parse({
      'days': [
        'junk',
        {'date': '2026-12-23', 'total': 'x', 'categories': 'x'},
      ],
    });
    expect(report.currency, 'USD');
    expect(report.day.total, 0);
    expect(report.day.categories, isEmpty);
    expect(report.previousDay.total, 0);
  });
}
