import 'package:cloud_functions/cloud_functions.dart';
import 'package:intl/intl.dart';
import 'package:kottra_app/models/daily_expenses.dart';
import 'package:kottra_app/models/daily_sales.dart';

/// The user's role in the store isn't allowed to see this report.
class ReportAccessDeniedException implements Exception {
  const ReportAccessDeniedException();
}

/// Reads a store's POS sales and expenses. They go through Cloud Functions
/// because the Firestore rules only open a store's money records to the store
/// selected in the POS.
class StoreReportService {
  StoreReportService({FirebaseFunctions? functions}) : _functions = functions;

  /// The multi-store functions run next to the database.
  static const String region = 'asia-east1';

  final FirebaseFunctions? _functions;

  /// Sales on [date] and the day before, by the store's own calendar.
  Future<DailySalesReport> getDailySales(String storeId, DateTime date) async =>
      DailySalesReport.fromMap(
        await _fetch('getMultiStoreSalesReport', storeId, date),
        dayKey: _dateKey(date),
        previousDayKey: _dateKey(_dayBefore(date)),
      );

  /// Expenses on [date] and the day before, by the store's own calendar.
  Future<DailyExpensesReport> getDailyExpenses(
    String storeId,
    DateTime date,
  ) async => DailyExpensesReport.fromMap(
    await _fetch('getMultiStoreExpenses', storeId, date),
    dayKey: _dateKey(date),
    previousDayKey: _dateKey(_dayBefore(date)),
  );

  /// The store's entry in a multi-store report over [date] and the day before.
  Future<Map<String, dynamic>> _fetch(
    String function,
    String storeId,
    DateTime date,
  ) async {
    final functions =
        _functions ?? FirebaseFunctions.instanceFor(region: region);
    final HttpsCallableResult<Object?> result;
    try {
      result = await functions.httpsCallable(function).call<Object?>({
        'startKey': _dateKey(_dayBefore(date)),
        'endKey': _dateKey(date),
        'storeIds': [storeId],
      });
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'permission-denied') {
        throw const ReportAccessDeniedException();
      }
      rethrow;
    }

    final data = result.data;
    final stores = data is Map ? data['stores'] : null;
    if (stores is List) {
      for (final store in stores) {
        if (store is Map && store['storeId'] == storeId) {
          return Map<String, dynamic>.from(store);
        }
      }
    }
    throw StateError('$function has no entry for this store.');
  }

  static DateTime _dayBefore(DateTime date) =>
      DateTime(date.year, date.month, date.day - 1);

  // Always Latin digits, whatever the app language.
  static String _dateKey(DateTime date) =>
      DateFormat('yyyy-MM-dd', 'en').format(date);
}
