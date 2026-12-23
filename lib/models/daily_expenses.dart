/// One store's recorded expenses for one calendar day, converted to the
/// store's base currency by the `getMultiStoreExpenses` Cloud Function.
class DailyExpenses {
  const DailyExpenses({this.total = 0, this.categories = const []});

  final double total;

  /// Largest first.
  final List<ExpenseCategoryTotal> categories;

  factory DailyExpenses.fromMap(Map<String, dynamic> map) {
    final categories = map['categories'];
    return DailyExpenses(
      total: _amount(map['total']),
      categories: [
        if (categories is List)
          for (final raw in categories)
            if (raw is Map)
              ExpenseCategoryTotal.fromMap(Map<String, dynamic>.from(raw)),
      ],
    );
  }
}

class ExpenseCategoryTotal {
  const ExpenseCategoryTotal({
    required this.name,
    required this.nameKhmer,
    required this.total,
  });

  final String name;
  final String nameKhmer;
  final double total;

  factory ExpenseCategoryTotal.fromMap(Map<String, dynamic> map) {
    final name = map['category'] is String ? map['category'] as String : '';
    final khmer = map['categoryKH'];
    return ExpenseCategoryTotal(
      name: name,
      nameKhmer: khmer is String && khmer.isNotEmpty ? khmer : name,
      total: _amount(map['total']),
    );
  }
}

double _amount(Object? value) => value is num ? value.toDouble() : 0;

/// A store's expenses on a day and on the day before it.
class DailyExpensesReport {
  const DailyExpensesReport({
    required this.day,
    required this.previousDay,
    this.currency = 'USD',
  });

  final DailyExpenses day;
  final DailyExpenses previousDay;

  /// The store's base currency: `USD` or `KHR`.
  final String currency;

  /// Reads one store's entry in the function's response. Days without any
  /// expense are left out of it, and count as zero.
  factory DailyExpensesReport.fromMap(
    Map<String, dynamic> map, {
    required String dayKey,
    required String previousDayKey,
  }) {
    final rawDays = map['days'];
    final days = <String, DailyExpenses>{
      if (rawDays is List)
        for (final raw in rawDays)
          if (raw is Map && raw['date'] is String)
            raw['date'] as String: DailyExpenses.fromMap(
              Map<String, dynamic>.from(raw),
            ),
    };
    return DailyExpensesReport(
      day: days[dayKey] ?? const DailyExpenses(),
      previousDay: days[previousDayKey] ?? const DailyExpenses(),
      currency: map['baseCurrency'] == 'KHR' ? 'KHR' : 'USD',
    );
  }
}
