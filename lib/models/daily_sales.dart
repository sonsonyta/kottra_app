/// One store's sales for one calendar day, in the store's base currency.
///
/// Comes from the `getMultiStoreSalesReport` Cloud Function, which adds up the
/// POS shifts opened that day, so it matches the POS Daily Sales report.
class DailySales {
  const DailySales({
    this.gross = 0,
    this.discount = 0,
    this.net = 0,
    this.unpaid,
    this.bills = 0,
  });

  final double gross;
  final double discount;
  final double net;

  /// Part of [net] customers still owed when their shift ended. A payment in a
  /// later shift doesn't lower it. Null when the server doesn't report it yet.
  final double? unpaid;
  final int bills;

  /// Part of [net] already paid; null when [unpaid] is unknown.
  double? get paid => unpaid == null ? null : net - unpaid!;

  factory DailySales.fromMap(Map<String, dynamic> map) => DailySales(
    gross: _number(map['gross']).toDouble(),
    discount: _number(map['discount']).toDouble(),
    net: _number(map['net']).toDouble(),
    unpaid: map['unpaid'] is num ? _number(map['unpaid']).toDouble() : null,
    bills: _number(map['bills']).toInt(),
  );

  static num _number(Object? value) => value is num ? value : 0;
}

/// A store's sales on a day and on the day before it.
class DailySalesReport {
  const DailySalesReport({
    required this.day,
    required this.previousDay,
    this.currency = 'USD',
  });

  final DailySales day;
  final DailySales previousDay;

  /// The store's base currency: `USD` or `KHR`.
  final String currency;

  /// Reads one store's entry in the function's response. Days without any
  /// shift are left out of it, and count as zero sales.
  factory DailySalesReport.fromMap(
    Map<String, dynamic> map, {
    required String dayKey,
    required String previousDayKey,
  }) {
    final rawDays = map['days'];
    final days = <String, DailySales>{
      if (rawDays is List)
        for (final raw in rawDays)
          if (raw is Map && raw['date'] is String)
            raw['date'] as String: DailySales.fromMap(
              Map<String, dynamic>.from(raw),
            ),
    };
    return DailySalesReport(
      day: days[dayKey] ?? const DailySales(),
      previousDay: days[previousDayKey] ?? const DailySales(),
      currency: map['baseCurrency'] == 'KHR' ? 'KHR' : 'USD',
    );
  }
}
