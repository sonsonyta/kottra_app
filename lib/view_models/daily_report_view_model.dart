import 'package:flutter/foundation.dart';
import 'package:kottra_app/models/store_user_role.dart';
import 'package:kottra_app/services/store_report_service.dart';

/// Backs a card on the management Home tab that shows one day's report [T],
/// such as sales or expenses.
class DailyReportViewModel<T> extends ChangeNotifier {
  DailyReportViewModel({
    required DateTime date,
    required Future<T> Function(DateTime date) load,
  }) : _date = date,
       _load = load {
    refresh();
  }

  final Future<T> Function(DateTime date) _load;

  DateTime _date;
  T? _report;
  bool _isLoading = false;
  bool _hasError = false;
  bool _isDenied = false;
  bool _disposed = false;

  /// Counts requests, so a slow answer for an earlier one is dropped.
  int _request = 0;

  /// The chosen day's report; null until it loads.
  T? get report => _report;
  bool get isLoading => _isLoading;

  /// Whether the last load failed. [report] may still hold older numbers.
  bool get hasError => _hasError;

  /// Whether the user's role may not see this report, so it should be hidden.
  bool get isDenied => _isDenied;

  /// Roles the report functions accept. Custom roles are refused there too.
  static bool canView(StoreUserRole role) => const {
    StoreRole.owner,
    StoreRole.admin,
    StoreRole.manager,
  }.contains(role.role);

  void setDate(DateTime date) {
    if (date == _date) return;
    _date = date;
    _report = null;
    refresh();
  }

  Future<void> refresh() async {
    final request = ++_request;
    _isLoading = true;
    _hasError = false;
    notifyListeners();

    T? report;
    var denied = false;
    try {
      report = await _load(_date);
    } on ReportAccessDeniedException {
      denied = true;
    } catch (e) {
      debugPrint('Error loading $T: $e');
    }
    if (_disposed || request != _request) return;

    if (denied) {
      _report = null;
    } else if (report != null) {
      _report = report;
    } else {
      _hasError = true;
    }
    // A failed load says nothing about access, so it leaves this as it was.
    if (denied || report != null) _isDenied = denied;
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
