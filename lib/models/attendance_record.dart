import 'package:cloud_firestore/cloud_firestore.dart';

enum LeaveType {
  paidLeave('Paid Leave'),
  unpaidLeave('Unpaid Leave'),
  sickLeave('Sick Leave'),
  annualLeave('Annual Leave'),
  other('Other');

  const LeaveType(this.value);

  final String value;

  static LeaveType? fromString(String? value) {
    if (value == null) return null;
    for (final s in LeaveType.values) {
      if (s.value == value) return s;
    }
    return null;
  }
}

enum AttendanceStatus {
  present('Present'),
  absent('Absent'),
  late('Late'),
  leave('Leave'),
  holiday('Holiday'),
  dayOff('Day Off');

  const AttendanceStatus(this.value);

  /// The string value stored in Firestore.
  final String value;

  static AttendanceStatus fromString(String value) {
    return AttendanceStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => AttendanceStatus.absent,
    );
  }
}

class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.storeId,
    required this.employeeId,
    required this.employeeName,
    required this.date,
    this.checkIn,
    this.checkOut,
    required this.status,
    this.lateMinutes = 0,
    this.earlyCheckOutMinutes = 0,
    this.lateExcused = false,
    this.checkOutNote,
    this.missedCheckOut = false,
    this.missedCheckOutExcused = false,
    this.autoAbsent = false,
    this.leaveType,
    this.lateCheckInNote,
    this.earlyCheckOutNote,
    this.leaveNote,
    this.absentNote,
    this.workingHours,
    this.overtimeHours,
    this.location,
    this.checkInLocation,
    this.checkOutLocation,
    this.checkInPhotoUrl,
    this.checkOutPhotoUrl,
  });

  final String id;
  final String storeId;
  final String employeeId;
  final String employeeName;

  final Timestamp date;
  final DateTime? checkIn;
  final DateTime? checkOut;

  final AttendanceStatus status;

  /// Minutes late past the employee's grace period (0 when on time). Written
  /// server-side on check-in; drives the late-arrival payroll deduction.
  final int lateMinutes;

  /// Minutes left early past the grace period (0 when on time). Charged with
  /// the late policy when the store enables `includeEarlyCheckOut`.
  final int earlyCheckOutMinutes;

  /// True when this day's lateness has been forgiven (an approved late-excuse
  /// request or a manual HR waiver). Excluded from the late-arrival deduction.
  final bool lateExcused;

  /// 'Miss Check-Out' when the server's auto check-out closed a day the
  /// employee forgot to check out of.
  final String? checkOutNote;

  /// True when an open session was closed as stale at the next check-in.
  final bool missedCheckOut;

  /// True when HR waived this day's missed check-out. Excluded from the
  /// missed check-out deduction.
  final bool missedCheckOutExcused;

  /// True for an Absent written by the auto-absent job. It blocks the
  /// employee's own check-in; a manager checking them in replaces it.
  final bool autoAbsent;

  final LeaveType? leaveType;
  final String? lateCheckInNote;
  final String? earlyCheckOutNote;
  final String? leaveNote;
  final String? absentNote;
  final double? workingHours;
  final double? overtimeHours;
  final GeoPoint? location;

  /// Where the employee was when checking in, written server-side as
  /// `checkinLocation`. Null when no coordinates were sent.
  final GeoPoint? checkInLocation;

  /// Where the employee was when checking out, written server-side as
  /// `checkoutLocation`. Null when no coordinates were sent.
  final GeoPoint? checkOutLocation;

  /// Download URL of the photo captured at check-in, when the store requires a
  /// photo on attendance. Null when not required or not yet uploaded.
  final String? checkInPhotoUrl;

  /// Download URL of the photo captured at check-out. Null when not required or
  /// not yet uploaded.
  final String? checkOutPhotoUrl;

  Duration? get duration {
    if (checkIn == null || checkOut == null) return null;
    return checkOut!.difference(checkIn!);
  }

  factory AttendanceRecord.fromMap(String id, Map<String, dynamic> map) {
    DateTime toDateTime(dynamic ts) {
      if (ts is DateTime) return ts;
      try {
        return (ts as dynamic).toDate() as DateTime;
      } catch (_) {
        return DateTime.now();
      }
    }

    return AttendanceRecord(
      id: id,
      storeId: map['storeId'] as String,
      employeeId: map['employeeId'] as String,
      employeeName: map['employeeName'] as String,
      date: map['date'] is Timestamp
          ? map['date'] as Timestamp
          : (map['date'] is String
              ? Timestamp.fromDate(DateTime.tryParse(map['date'] as String) ?? DateTime.now())
              : Timestamp.now()),
      checkIn: map['checkIn'] != null ? toDateTime(map['checkIn']) : null,
      checkOut: map['checkOut'] != null ? toDateTime(map['checkOut']) : null,
      status: AttendanceStatus.fromString(map['status'] as String),
      lateMinutes: (map['lateMinutes'] as num?)?.toInt() ?? 0,
      earlyCheckOutMinutes:
          (map['earlyCheckOutMinutes'] as num?)?.toInt() ?? 0,
      lateExcused: map['lateExcused'] as bool? ?? false,
      checkOutNote: map['checkOutNote'] as String?,
      missedCheckOut: map['missedCheckOut'] as bool? ?? false,
      missedCheckOutExcused: map['missedCheckOutExcused'] as bool? ?? false,
      autoAbsent: map['autoAbsent'] as bool? ?? false,
      leaveType: LeaveType.fromString(map['leaveType'] as String?),
      lateCheckInNote: map['lateCheckInNote'] as String?,
      earlyCheckOutNote: map['earlyCheckOutNote'] as String?,
      leaveNote: map['leaveNote'] as String?,
      absentNote: map['absentNote'] as String?,
      workingHours: (map['workingHours'] as num?)?.toDouble(),
      overtimeHours: (map['overtimeHours'] as num?)?.toDouble(),
      location: map['location'] is GeoPoint ? map['location'] as GeoPoint : null,
      checkInLocation: map['checkinLocation'] is GeoPoint
          ? map['checkinLocation'] as GeoPoint
          : null,
      checkOutLocation: map['checkoutLocation'] is GeoPoint
          ? map['checkoutLocation'] as GeoPoint
          : null,
      checkInPhotoUrl: map['checkInPhotoUrl'] as String?,
      checkOutPhotoUrl: map['checkOutPhotoUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'storeId': storeId,
        'employeeId': employeeId,
        'employeeName': employeeName,
        'date': date,
        'checkIn': checkIn,
        'checkOut': checkOut,
        'status': status.value,
        'lateMinutes': lateMinutes,
        if (lateExcused) 'lateExcused': true,
        if (checkOutNote != null) 'checkOutNote': checkOutNote,
        if (missedCheckOut) 'missedCheckOut': true,
        if (missedCheckOutExcused) 'missedCheckOutExcused': true,
        if (autoAbsent) 'autoAbsent': true,
        if (leaveType != null) 'leaveType': leaveType!.value,
        if (lateCheckInNote != null) 'lateCheckInNote': lateCheckInNote,
        if (earlyCheckOutNote != null) 'earlyCheckOutNote': earlyCheckOutNote,
        if (leaveNote != null) 'leaveNote': leaveNote,
        if (absentNote != null) 'absentNote': absentNote,
        if (workingHours != null) 'workingHours': workingHours,
        if (overtimeHours != null) 'overtimeHours': overtimeHours,
        if (location != null) 'location': location,
        if (checkInLocation != null) 'checkinLocation': checkInLocation,
        if (checkOutLocation != null) 'checkoutLocation': checkOutLocation,
        if (checkInPhotoUrl != null) 'checkInPhotoUrl': checkInPhotoUrl,
        if (checkOutPhotoUrl != null) 'checkOutPhotoUrl': checkOutPhotoUrl,
      };
}