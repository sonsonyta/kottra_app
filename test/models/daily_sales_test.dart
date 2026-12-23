import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/models/daily_sales.dart';

void main() {
  DailySalesReport parse(Map<String, dynamic> map) => DailySalesReport.fromMap(
    map,
    dayKey: '2026-12-23',
    previousDayKey: '2026-12-22',
  );

  test('picks the day and the day before by date', () {
    final report = parse({
      'baseCurrency': 'KHR',
      'days': [
        {'date': '2026-12-22', 'net': 100, 'gross': 120},
        {
          'date': '2026-12-23',
          'net': 90.5,
          'gross': 100,
          'discount': 9.5,
          'bills': 7,
        },
      ],
    });
    expect(report.currency, 'KHR');
    expect(report.previousDay.net, 100);
    expect(report.day.net, 90.5);
    expect(report.day.gross, 100);
    expect(report.day.discount, 9.5);
    expect(report.day.bills, 7);
  });

  test('a day without shifts counts as zero', () {
    final report = parse({
      'days': [
        {'date': '2026-12-22', 'net': 100},
      ],
    });
    expect(report.day.net, 0);
    expect(report.day.bills, 0);
    expect(report.previousDay.net, 100);
  });

  test('missing or junk values fall back to zero and USD', () {
    final report = parse({
      'days': [
        'junk',
        {'date': '2026-12-23', 'net': 'x'},
      ],
    });
    expect(report.currency, 'USD');
    expect(report.day.net, 0);
    expect(parse({}).day.net, 0);
  });

  test('paid is what is left of net after unpaid', () {
    final report = parse({
      'days': [
        {'date': '2026-12-22', 'net': 100},
        {'date': '2026-12-23', 'net': 100, 'unpaid': 30},
      ],
    });
    expect(report.day.paid, 70);
    expect(report.previousDay.unpaid, isNull);
    expect(report.previousDay.paid, isNull);
  });
}
