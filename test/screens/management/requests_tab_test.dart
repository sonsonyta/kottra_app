import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/models/early_leave_request.dart';
import 'package:kottra_app/models/late_excuse_request.dart';
import 'package:kottra_app/models/leave_request.dart';
import 'package:kottra_app/models/salary_advance.dart';
import 'package:kottra_app/screens/management/requests/advance_requests_view.dart';
import 'package:kottra_app/screens/management/requests/early_leave_requests_view.dart';
import 'package:kottra_app/screens/management/requests/late_excuse_requests_view.dart';
import 'package:kottra_app/screens/management/requests/leave_requests_view.dart';
import 'package:kottra_app/screens/management/requests/requests_tab.dart';
import 'package:kottra_app/view_models/store_management_view_model.dart';

class _FakeViewModel extends ChangeNotifier
    implements StoreManagementViewModel {
  @override
  RequestsSection requestsSection = RequestsSection.leave;

  @override
  int navIndex = 0;

  @override
  void onRequestsSectionChanged(RequestsSection section) =>
      requestsSection = section;

  @override
  void openRequests(RequestsSection section) {
    requestsSection = section;
    navIndex = 2;
    notifyListeners();
  }

  void goHome() {
    navIndex = 0;
    notifyListeners();
  }

  @override
  int get pendingLeaveCount => 0;
  @override
  int get pendingLateExcuseCount => 0;
  @override
  int get pendingEarlyLeaveCount => 0;
  @override
  int get pendingAdvanceCount => 0;
  @override
  bool get leavesLoading => false;
  @override
  bool get lateExcusesLoading => false;
  @override
  bool get earlyLeaveLoading => false;
  @override
  bool get advancesLoading => false;
  @override
  List<LeaveRequest> get leaves => const [];
  @override
  List<LateExcuseRequest> get lateExcuses => const [];
  @override
  List<EarlyLeaveRequest> get earlyLeave => const [];
  @override
  List<SalaryAdvance> get advances => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _views = {
  RequestsSection.leave: LeaveRequestsView,
  RequestsSection.late: LateExcuseRequestsView,
  RequestsSection.earlyLeave: EarlyLeaveRequestsView,
  RequestsSection.advance: AdvanceRequestsView,
};

void main() {
  late _FakeViewModel viewModel;

  Future<void> pump(WidgetTester tester) async {
    viewModel = _FakeViewModel();
    addTearDown(viewModel.dispose);
    // Same shell as StoreManagementScreen: the tab is built while hidden.
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) => IndexedStack(
            index: viewModel.navIndex,
            children: [
              const SizedBox(),
              const SizedBox(),
              ManagementRequestsTab(viewModel: viewModel),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final section in RequestsSection.enabled) {
    testWidgets('opens on the ${section.name} section', (tester) async {
      await pump(tester);

      viewModel.openRequests(section);
      await tester.pumpAndSettle();

      expect(find.byType(_views[section]!).hitTestable(), findsOneWidget);
    });
  }

  testWidgets('reopens the requested section after the user changed tab', (
    tester,
  ) async {
    await pump(tester);
    viewModel.openRequests(RequestsSection.leave);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Tab).at(1));
    await tester.pumpAndSettle();
    expect(viewModel.requestsSection, RequestsSection.late);

    // Unrelated updates leave the user's tab alone.
    viewModel.goHome();
    await tester.pumpAndSettle();
    expect(viewModel.requestsSection, RequestsSection.late);

    viewModel.openRequests(RequestsSection.leave);
    await tester.pumpAndSettle();
    expect(find.byType(LeaveRequestsView).hitTestable(), findsOneWidget);
  });
}
