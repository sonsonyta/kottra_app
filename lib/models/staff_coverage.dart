import 'package:kottra_app/models/attendance_record.dart';
import 'package:kottra_app/models/hr_employee.dart';

/// How a store's active staff are covered on one day, for the manager Home
/// tab: how many checked in, who has no attendance record yet, and who is
/// still on shift.
///
/// Only employees with [EmployeeStatus.active] count. Each employee counts
/// once, even when they have more than one record for the day.
class StaffCoverage {
  const StaffCoverage({
    required this.totalStaff,
    required this.checkedIn,
    required this.notCheckedIn,
    required this.onShift,
  });

  /// Builds the coverage for one day from the store's employees and that
  /// day's attendance [records].
  factory StaffCoverage.compute(
    List<HREmployee> employees,
    List<AttendanceRecord> records,
  ) {
    final activeIds = {
      for (final e in employees)
        if (e.status == EmployeeStatus.active) e.id,
    };
    final withRecord = <String>{};
    final checkedIn = <String>{};
    final onShift = <String>{};
    for (final r in records) {
      if (!activeIds.contains(r.employeeId)) continue;
      withRecord.add(r.employeeId);
      final worked =
          r.status == AttendanceStatus.present ||
          r.status == AttendanceStatus.late;
      if (!worked) continue;
      checkedIn.add(r.employeeId);
      if (r.checkIn != null && r.checkOut == null) onShift.add(r.employeeId);
    }
    return StaffCoverage(
      totalStaff: activeIds.length,
      checkedIn: checkedIn.length,
      notCheckedIn: activeIds.length - withRecord.length,
      onShift: onShift.length,
    );
  }

  static const empty = StaffCoverage(
    totalStaff: 0,
    checkedIn: 0,
    notCheckedIn: 0,
    onShift: 0,
  );

  /// Active employees.
  final int totalStaff;

  /// Active employees marked Present or Late for the day.
  final int checkedIn;

  /// Active employees with no attendance record at all for the day: not
  /// checked in, not marked absent, and not on leave, a day off or a holiday.
  final int notCheckedIn;

  /// Active employees who checked in and haven't checked out. On a past day
  /// this means they never checked out.
  final int onShift;

  /// Share of active staff checked in, from 0 to 1.
  double get checkedInRatio =>
      totalStaff == 0 ? 0 : (checkedIn / totalStaff).clamp(0, 1).toDouble();
}
