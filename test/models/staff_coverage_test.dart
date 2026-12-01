import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/models/attendance_record.dart';
import 'package:kottra_app/models/hr_employee.dart';
import 'package:kottra_app/models/staff_coverage.dart';

final _day = DateTime(2026, 12, 1);

HREmployee _employee(String id, {String status = 'Active'}) =>
    HREmployee.fromMap(id, {
      'storeId': 's1',
      'firstName': id,
      'lastName': 'B',
      'employeeCode': id,
      'gender': 'Male',
      'phoneNumber': '012',
      'position': 'Staff',
      'employmentType': 'Full-time',
      'startWorkingTime': '08:00',
      'endWorkingTime': '17:00',
      'status': status,
      'joinDate': Timestamp.fromDate(DateTime(2026, 1, 1)),
      'basicSalary': 300,
      'currency': 'USD',
      'paymentMethod': 'Cash',
      'createdAt': Timestamp.fromDate(DateTime(2026, 1, 1)),
      'updatedAt': Timestamp.fromDate(DateTime(2026, 1, 1)),
    });

AttendanceRecord _record(
  String employeeId,
  AttendanceStatus status, {
  String? id,
  DateTime? checkIn,
  DateTime? checkOut,
}) => AttendanceRecord(
  id: id ?? 'r_$employeeId',
  storeId: 's1',
  employeeId: employeeId,
  employeeName: employeeId,
  date: Timestamp.fromDate(_day),
  status: status,
  checkIn: checkIn,
  checkOut: checkOut,
);

void main() {
  final nineAm = DateTime(2026, 12, 1, 9);
  final fivePm = DateTime(2026, 12, 1, 17);

  test('counts checked in, on shift and not checked in staff', () {
    final coverage = StaffCoverage.compute(
      [
        for (final id in ['a', 'b', 'c', 'd', 'e', 'f']) _employee(id),
      ],
      [
        _record('a', AttendanceStatus.present, checkIn: nineAm),
        _record('b', AttendanceStatus.late, checkIn: nineAm, checkOut: fivePm),
        _record('c', AttendanceStatus.absent),
        _record('d', AttendanceStatus.dayOff),
        // e and f have no record.
      ],
    );

    expect(coverage.totalStaff, 6);
    expect(coverage.checkedIn, 2);
    expect(coverage.onShift, 1);
    expect(coverage.notCheckedIn, 2);
    expect(coverage.checkedInRatio, closeTo(2 / 6, 1e-9));
  });

  test('leave and holiday records are not "not checked in"', () {
    final coverage = StaffCoverage.compute(
      [_employee('a'), _employee('b')],
      [
        _record('a', AttendanceStatus.leave),
        _record('b', AttendanceStatus.holiday),
      ],
    );

    expect(coverage.notCheckedIn, 0);
    expect(coverage.checkedIn, 0);
  });

  test('only active employees count', () {
    final coverage = StaffCoverage.compute(
      [
        _employee('a'),
        _employee('resigned', status: 'Resigned'),
        _employee('away', status: 'On Leave'),
      ],
      [_record('resigned', AttendanceStatus.present, checkIn: nineAm)],
    );

    expect(coverage.totalStaff, 1);
    expect(coverage.checkedIn, 0);
    expect(coverage.onShift, 0);
    expect(coverage.notCheckedIn, 1);
  });

  test('an employee with several records counts once', () {
    final coverage = StaffCoverage.compute(
      [_employee('a')],
      [
        _record(
          'a',
          AttendanceStatus.present,
          id: 'r1',
          checkIn: nineAm,
          checkOut: DateTime(2026, 12, 1, 12),
        ),
        _record(
          'a',
          AttendanceStatus.present,
          id: 'r2',
          checkIn: DateTime(2026, 12, 1, 13),
        ),
      ],
    );

    expect(coverage.checkedIn, 1);
    expect(coverage.onShift, 1);
    expect(coverage.notCheckedIn, 0);
  });

  test('an auto-Absent with a check-in time is not on shift', () {
    final coverage = StaffCoverage.compute(
      [_employee('a')],
      [_record('a', AttendanceStatus.absent, checkIn: nineAm)],
    );

    expect(coverage.onShift, 0);
    expect(coverage.checkedIn, 0);
  });

  test('no staff gives a zero ratio', () {
    final coverage = StaffCoverage.compute(const [], const []);

    expect(coverage.totalStaff, 0);
    expect(coverage.checkedInRatio, 0);
  });
}
