import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/models/store_user_role.dart';
import 'package:kottra_app/services/store_report_service.dart';
import 'package:kottra_app/view_models/daily_report_view_model.dart';

void main() {
  final day = DateTime(2026, 12, 23);
  final other = DateTime(2026, 12, 20);
  late List<DateTime> dates;
  late List<Completer<int>> calls;
  late DailyReportViewModel<int> vm;

  setUp(() {
    dates = [];
    calls = [];
    vm = DailyReportViewModel<int>(
      date: day,
      load: (date) {
        dates.add(date);
        calls.add(Completer());
        return calls.last.future;
      },
    );
  });

  test('loads the given day', () async {
    expect(vm.isLoading, isTrue);
    calls.single.complete(5);
    await pumpEventQueue();
    expect(dates, [day]);
    expect(vm.isLoading, isFalse);
    expect(vm.report, 5);
  });

  test('a slow answer for an earlier day is dropped', () async {
    vm.setDate(other);
    calls[1].complete(2);
    await pumpEventQueue();
    calls[0].complete(1);
    await pumpEventQueue();
    expect(dates, [day, other]);
    expect(vm.report, 2);
  });

  test('changing the day clears the old numbers', () async {
    calls.single.complete(5);
    await pumpEventQueue();
    vm.setDate(other);
    expect(vm.report, isNull);
    expect(vm.isLoading, isTrue);
  });

  test('a failed refresh keeps the numbers and can be retried', () async {
    calls.single.complete(5);
    await pumpEventQueue();
    vm.refresh();
    calls[1].completeError(Exception('offline'));
    await pumpEventQueue();
    expect(vm.hasError, isTrue);
    expect(vm.isLoading, isFalse);
    expect(vm.report, 5);

    vm.refresh();
    calls[2].complete(6);
    await pumpEventQueue();
    expect(vm.hasError, isFalse);
    expect(vm.report, 6);
  });

  test('losing access hides the numbers until access is back', () async {
    calls.single.complete(5);
    await pumpEventQueue();
    vm.refresh();
    calls[1].completeError(const ReportAccessDeniedException());
    await pumpEventQueue();
    expect(vm.isDenied, isTrue);
    expect(vm.hasError, isFalse);
    expect(vm.report, isNull);

    vm.refresh();
    calls[2].completeError(Exception('offline'));
    await pumpEventQueue();
    expect(vm.isDenied, isTrue);

    vm.refresh();
    calls[3].complete(6);
    await pumpEventQueue();
    expect(vm.isDenied, isFalse);
    expect(vm.report, 6);
  });

  test('an answer after dispose is ignored', () async {
    vm.dispose();
    calls.single.complete(5);
    await pumpEventQueue();
    expect(vm.report, isNull);
  });

  test('only owners, admins and managers can view reports', () {
    bool canView(String role) =>
        DailyReportViewModel.canView(StoreUserRole(uid: 'u', role: role));
    expect(canView(StoreRole.owner), isTrue);
    expect(canView(StoreRole.admin), isTrue);
    expect(canView(StoreRole.manager), isTrue);
    expect(canView(StoreRole.cashier), isFalse);
    expect(canView('custom-role-id'), isFalse);
  });
}
