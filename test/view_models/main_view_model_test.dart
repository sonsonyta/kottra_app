import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kottra_app/models/hr_payroll_run.dart';
import 'package:kottra_app/models/store.dart';
import 'package:kottra_app/services/auth_service.dart';
import 'package:kottra_app/services/employee_service.dart';
import 'package:kottra_app/services/payroll_run_service.dart';
import 'package:kottra_app/services/payslip_service.dart';
import 'package:kottra_app/services/store_service.dart';
import 'package:kottra_app/view_models/employee_identity.dart';
import 'package:kottra_app/view_models/main_view_model.dart';

class FakeUser implements User {
  FakeUser({required this.uid, this.email, this.displayName});

  @override
  final String uid;

  @override
  final String? email;

  @override
  final String? displayName;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakeFirebaseAuth implements FirebaseAuth {
  FakeFirebaseAuth({this.user});

  final User? user;

  @override
  User? get currentUser => user;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakeAuthService implements AuthServiceBase {
  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {}

  @override
  Future<bool> signInWithGoogle() async => true;

  @override
  Future<bool> signInWithApple() async => true;

  @override
  Future<void> signInWithEmployeeToken(String loginToken) async {}

  int signOutCalls = 0;

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

class FakeEmployeeService implements EmployeeService {
  FakeEmployeeService({this.employeeStream});

  final Stream<HREmployee?>? employeeStream;

  @override
  Stream<List<HREmployee>> streamActiveEmployees(String storeId) =>
      Stream.value(const []);

  @override
  Stream<List<HREmployee>> streamAllEmployees(String storeId) =>
      Stream.value(const []);

  @override
  Stream<HREmployee?> streamEmployee(String storeId, String employeeId) =>
      employeeStream ?? Stream.value(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakePayslipService implements PayslipService {
  @override
  Stream<List<HRPayslip>> streamEmployeePayslips(String employeeId) =>
      Stream.value(const []);

  @override
  Stream<List<HRPayslip>> streamRunPayslips(String payrollRunId) =>
      Stream.value(const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakePayrollRunService implements PayrollRunService {
  @override
  Stream<List<HRPayrollRun>> streamStoreRuns(String storeId) =>
      Stream.value(const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakeStoreService implements StoreService {
  @override
  Future<Store?> getStore(String storeId) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('parseEmployeeUid', () {
    test('parses a valid hr_employee uid', () {
      expect(
        parseEmployeeUid('hr_employee:store-1:emp-1'),
        (storeId: 'store-1', employeeId: 'emp-1'),
      );
    });

    test('returns null for invalid uid formats', () {
      expect(parseEmployeeUid('hr_employee:store-1'), isNull);
      expect(parseEmployeeUid('user:store-1:emp-1'), isNull);
    });
  });

  group('MainViewModel', () {
    test('updates tab index and notifies listeners', () async {
      final viewModel = MainViewModel(
        authService: FakeAuthService(),
        firebaseAuth: FakeFirebaseAuth(user: FakeUser(uid: 'hr_employee:s:e')),
        employeeService: FakeEmployeeService(),
        payslipService: FakePayslipService(),
        payrollRunService: FakePayrollRunService(),
        storeService: FakeStoreService(),
      );
      var notifications = 0;
      viewModel.addListener(() => notifications++);

      viewModel.setTabIndex(1);

      expect(viewModel.currentTabIndex, 1);
      expect(notifications, 1);

      viewModel.setTabIndex(1); // no-op
      expect(notifications, 1);

      await Future.delayed(Duration.zero);
      viewModel.dispose();
    });

    test('userName falls back to email prefix', () async {
      final viewModel = MainViewModel(
        authService: FakeAuthService(),
        firebaseAuth: FakeFirebaseAuth(
          user: FakeUser(uid: 'hr_employee:s:e', email: 'alex@example.com'),
        ),
        employeeService: FakeEmployeeService(),
        payslipService: FakePayslipService(),
        payrollRunService: FakePayrollRunService(),
        storeService: FakeStoreService(),
      );

      expect(viewModel.userName, 'alex');

      await Future.delayed(Duration.zero);
      viewModel.dispose();
    });
  });

  group('MainViewModel deactivated employee', () {
    HREmployee employeeWith(String status) => HREmployee.fromMap('e', {
          'storeId': 's',
          'firstName': 'A',
          'lastName': 'B',
          'employeeCode': 'E1',
          'gender': 'Male',
          'phoneNumber': '012',
          'position': 'Staff',
          'employmentType': 'Full-time',
          'status': status,
          'joinDate': Timestamp.fromDate(DateTime(2026, 1, 1)),
          'basicSalary': 300,
          'currency': 'USD',
          'paymentMethod': 'Cash',
          'createdAt': Timestamp.fromDate(DateTime(2026, 1, 1)),
          'updatedAt': Timestamp.fromDate(DateTime(2026, 1, 1)),
        });

    MainViewModel buildViewModel(
      FakeAuthService authService,
      Stream<HREmployee?> employees,
    ) =>
        MainViewModel(
          authService: authService,
          firebaseAuth:
              FakeFirebaseAuth(user: FakeUser(uid: 'hr_employee:s:e')),
          employeeService: FakeEmployeeService(employeeStream: employees),
          payslipService: FakePayslipService(),
          payrollRunService: FakePayrollRunService(),
          storeService: FakeStoreService(),
        );

    setUp(SignOutNotice.take);

    for (final status in ['Resigned', 'Terminated']) {
      test('signs out once when the employee becomes $status', () async {
        final authService = FakeAuthService();
        final controller = StreamController<HREmployee?>();
        final viewModel = buildViewModel(authService, controller.stream);

        controller.add(employeeWith(status));
        controller.add(employeeWith(status));
        await Future.delayed(Duration.zero);

        expect(authService.signOutCalls, 1);
        expect(SignOutNotice.take(), deactivatedAccountMessage);

        await controller.close();
        viewModel.dispose();
      });
    }

    test('does not sign out an On Leave employee', () async {
      final authService = FakeAuthService();
      final viewModel =
          buildViewModel(authService, Stream.value(employeeWith('On Leave')));
      await Future.delayed(Duration.zero);

      expect(authService.signOutCalls, 0);
      expect(SignOutNotice.take(), isNull);

      viewModel.dispose();
    });
  });
}
