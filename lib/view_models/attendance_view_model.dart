import 'dart:async';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:kottra_app/models/attendance_record.dart';
import 'package:kottra_app/models/early_leave_request.dart';
import 'package:kottra_app/models/hr_employee.dart';
import 'package:kottra_app/models/hr_settings.dart';
import 'package:kottra_app/models/payroll_deductions.dart';
import 'package:kottra_app/models/pending_attendance_action.dart';
import 'package:kottra_app/services/holiday_service.dart';
import 'package:kottra_app/services/attendance_photo_service.dart';
import 'package:kottra_app/services/attendance_service.dart';
import 'package:kottra_app/services/attendance_sync_service.dart';
import 'package:kottra_app/services/early_leave_service.dart';
import 'package:kottra_app/services/employee_service.dart';
import 'package:kottra_app/services/location_service.dart';
import 'package:kottra_app/services/offline_attendance_queue.dart';
import 'package:kottra_app/services/settings_service.dart';
import 'package:kottra_app/services/store_service.dart';
import 'package:kottra_app/config/feature_flags.dart';
import 'package:kottra_app/view_models/employee_identity.dart';
import 'package:timezone/timezone.dart' as tz;

export 'package:kottra_app/models/attendance_record.dart';
export 'package:kottra_app/models/payroll_deductions.dart';
export 'package:kottra_app/services/attendance_service.dart'
    show CheckInResult, CheckOutResult;

/// Thrown by [AttendanceViewModel.checkIn]/[AttendanceViewModel.checkOut] when
/// a remote employee's location couldn't be read (services off, permission
/// denied or no fix). The backend requires coordinates for remote attendance.
class LocationRequiredException implements Exception {
  const LocationRequiredException();
}

/// Thrown by [AttendanceViewModel.checkIn] when the store's check-in window
/// is closed, so the employee isn't sent to the backend (or the offline
/// queue) with a check-in it would reject. [time] is when the window opens
/// ([CheckInAvailability.notYetOpen]) or when the shift ended
/// ([CheckInAvailability.shiftEnded]), in the store's timezone.
class CheckInWindowClosedException implements Exception {
  const CheckInWindowClosedException(this.availability, this.time);

  final CheckInAvailability availability;
  final DateTime time;
}

class AttendanceViewModel extends ChangeNotifier {
  static const int maxHoursBeforeStaleCheckIn = 18;
  static const int minHoursBeforeNewCheckIn = 8;
  static const Duration optimisticTimeout = Duration(seconds: 10);

  /// How long after check-in the employee must wait before checking out.
  /// The check-in button turns into the check-out button in place, so without
  /// this a double tap checks the employee in and straight back out. Matches
  /// `MIN_EMPLOYEE_SHIFT_MS` in the `employeeCheckOutV1` Cloud Function.
  static const Duration defaultCheckOutLockDuration = Duration(minutes: 1);

  AttendanceViewModel({
    FirebaseAuth? firebaseAuth,
    AttendanceService? attendanceService,
    LocationServiceBase? locationService,
    StoreService? storeService,
    SettingsService? settingsService,
    EmployeeService? employeeService,
    EarlyLeaveService? earlyLeaveService,
    HolidayService? holidayService,
    AttendancePhotoService? photoService,
    OfflineAttendanceQueue? offlineQueue,
    AttendanceSyncService? syncService,
    ConnectivityProbe? connectivity,
    Duration checkOutLockDuration = defaultCheckOutLockDuration,
    ({String storeId, String employeeId})? identity,
    DateTime Function()? clock,
  }) : _checkOutLockDuration = checkOutLockDuration,
       _explicitIdentity = identity,
       _clock = clock ?? DateTime.now,
       _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _attendanceService = attendanceService ?? AttendanceService(),
       _locationService = locationService ?? const LocationService(),
       _storeService = storeService ?? StoreService(),
       _settingsService = settingsService ?? SettingsService(),
       _employeeService = employeeService ?? EmployeeService(),
       _earlyLeaveService = earlyLeaveService ?? EarlyLeaveService(),
       _holidayService = holidayService,
       _photoService = photoService ?? AttendancePhotoService(),
       _queue = offlineQueue ?? OfflineAttendanceQueue() {
    _syncService =
        syncService ??
        AttendanceSyncService(
          queue: _queue,
          attendanceService: _attendanceService,
          photoService: _photoService,
          connectivity: connectivity,
        );
    _subscribeToAttendance();
    _subscribeToDeductionInputs();
    _loadStoreTimezone();
    _initOfflineQueue();
  }

  final Duration _checkOutLockDuration;
  final DateTime Function() _clock;

  /// The employee to act as, when not an employee-token login — e.g. a manager
  /// whose store user account is linked to their own employee record. Null
  /// means the identity is parsed from the signed-in UID.
  final ({String storeId, String employeeId})? _explicitIdentity;
  final FirebaseAuth _firebaseAuth;
  final AttendanceService _attendanceService;
  final LocationServiceBase _locationService;
  final StoreService _storeService;
  final SettingsService _settingsService;
  final EmployeeService _employeeService;
  final EarlyLeaveService _earlyLeaveService;
  // Created on first use, so tests that don't pass one never touch Firebase.
  HolidayService? _holidayService;
  final AttendancePhotoService _photoService;
  final OfflineAttendanceQueue _queue;
  late final AttendanceSyncService _syncService;

  /// The store's configured IANA timezone (e.g. `Asia/Phnom_Penh`), used so
  /// shift/attendance-day calculations match the server regardless of the
  /// employee device's local timezone. Falls back to the device timezone
  /// until loaded or if the store hasn't been migrated to set it.
  String? _storeTimezone;

  // The store's optional check-in window (see Store.checkInWindowEnabled).
  bool _checkInWindowEnabled = false;
  int _checkInEarlyMinutes = 60;

  StreamSubscription<List<AttendanceRecord>>? _historySub;
  StreamSubscription<List<AttendanceRecord>>? _leaveRecordsSub;
  StreamSubscription<List<EarlyLeaveRequest>>? _earlyLeaveSub;
  StreamSubscription<HrSettings>? _settingsSub;
  StreamSubscription<HREmployee?>? _employeeSub;

  HrSettings? _hrSettings;
  HREmployee? _employee;

  AttendanceRecord? _todayRecord;
  List<AttendanceRecord> _history = [];
  // Every Leave record, for leave past the yearly limit (null until loaded).
  List<AttendanceRecord>? _leaveRecords;
  // Store-local days with approved early leave (early minutes not charged).
  Set<String> _earlyLeaveDays = const {};
  // Public holidays this month (earlyLeaveDayKey format): no late deduction.
  Set<String> _holidayDays = const {};

  String? _optimisticAttendanceId;
  DateTime? _optimisticCheckInAt;
  Timer? _optimisticTimer;
  Timer? _checkOutLockTimer;

  bool _isActionLoading = false;
  bool get isActionLoading => _isActionLoading;

  /// True until [defaultCheckOutLockDuration] has passed since check-in;
  /// [checkOut] is a no-op and the check-out button is disabled meanwhile.
  bool get isCheckOutLocked => _checkOutLockTimer?.isActive ?? false;

  /// Starts the check-out lock for whatever is left of the minimum shift,
  /// measured from the current check-in time. Also runs when today's record
  /// arrives, so reopening the app right after checking in stays locked.
  /// Clamped to the full duration so a device clock behind the server's
  /// check-in timestamp can't lock the button for longer.
  void _lockCheckOut() {
    if (isCheckOutLocked || !isCheckedIn) return;
    final at = checkInTime;
    if (at == null) return;
    var remaining = _checkOutLockDuration - DateTime.now().difference(at);
    if (remaining > _checkOutLockDuration) remaining = _checkOutLockDuration;
    if (remaining <= Duration.zero) return;
    _checkOutLockTimer = Timer(remaining, () {
      if (!_disposed) notifyListeners();
    });
  }

  bool _disposed = false;

  ({String storeId, String employeeId})? get _identity {
    if (_explicitIdentity != null) return _explicitIdentity;
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) return null;
    return parseEmployeeUid(uid);
  }

  /// Loads any check-in/out actions queued under this employee, keeps the UI
  /// in sync with queue changes, and starts the background syncer so they
  /// replay as soon as connectivity is available.
  Future<void> _initOfflineQueue() async {
    final identity = _identity;
    if (identity == null) return;
    _queue.addListener(_onQueueChanged);
    await _queue.loadFor(identity.storeId, identity.employeeId);
    _syncService.start();
    if (!_disposed) notifyListeners();
  }

  void _onQueueChanged() {
    if (!_disposed) notifyListeners();
  }

  /// The most recently queued action for this employee, or null when the queue
  /// is empty. Drives the optimistic offline UI state until the action syncs
  /// and the Firestore stream takes over.
  PendingAttendanceAction? get _latestPending {
    final identity = _identity;
    if (identity == null) return null;
    PendingAttendanceAction? latest;
    for (final a in _queue.actions) {
      if (a.storeId == identity.storeId &&
          a.employeeId == identity.employeeId) {
        latest = a;
      }
    }
    return latest;
  }

  /// Whether one or more check-in/out actions are waiting to sync.
  bool get hasPendingSync => _latestPending != null;

  /// Whether the syncer is currently replaying queued actions.
  bool get isSyncing => _syncService.isSyncing;

  /// Manually kicks a drain of the offline queue — e.g. when the user taps the
  /// pending-sync badge. Safe to call anytime; it no-ops when nothing is queued
  /// or the device is offline.
  Future<void> retrySync() => _syncService.sync();

  String _newLocalId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}';

  void _subscribeToAttendance() {
    final identity = _identity;
    if (identity == null) return;

    _historySub?.cancel();
    _historySub = _attendanceService
        .streamHistory(identity.storeId, identity.employeeId, limit: 90)
        .listen((records) {
          _history = records;
          _updateTodayRecord();
          notifyListeners();
        });

    _leaveRecordsSub?.cancel();
    _leaveRecordsSub = _attendanceService
        .streamLeaveRecords(identity.storeId, identity.employeeId)
        .listen(
          (records) {
            _leaveRecords = records;
            if (!_disposed) notifyListeners();
          },
          onError: (Object e) => debugPrint('Error loading leave records: $e'),
        );

    _earlyLeaveSub?.cancel();
    _earlyLeaveSub = _earlyLeaveService
        .streamEmployeeRequests(identity.storeId, identity.employeeId)
        .listen((requests) {
          _earlyLeaveDays = requests
              .where((r) => r.status == EarlyLeaveStatus.approved)
              .map((r) => earlyLeaveDayKey(_inStoreZone(r.date)))
              .toSet();
          if (!_disposed) notifyListeners();
        }, onError: (Object e) => debugPrint('Error loading early leave: $e'));

    _loadHolidays(identity.storeId);
  }

  Future<void> _loadHolidays(String storeId) async {
    try {
      final holidays = await (_holidayService ??= HolidayService()).fetchMonth(
        storeId,
        _now(),
      );
      _holidayDays = holidays
          .map((h) => earlyLeaveDayKey(_inStoreZone(h.date)))
          .toSet();
      if (!_disposed) notifyListeners();
    } catch (e) {
      debugPrint('Error loading holidays: $e');
    }
  }

  /// Streams the two slow-moving inputs to the deduction figure — the store's
  /// HR settings and the employee's own record (salary/currency). The running
  /// deduction itself recomputes live off the attendance stream; these just
  /// keep the config and salary current.
  void _subscribeToDeductionInputs() {
    final identity = _identity;
    if (identity == null) return;

    _settingsSub?.cancel();
    _settingsSub = _settingsService.streamHrSettings(identity.storeId).listen((
      settings,
    ) {
      _hrSettings = settings;
      if (!_disposed) notifyListeners();
    }, onError: (Object e) => debugPrint('Error loading HR settings: $e'));

    _employeeSub?.cancel();
    _employeeSub = _employeeService
        .streamEmployee(identity.storeId, identity.employeeId)
        .listen((employee) {
          _employee = employee;
          if (!_disposed) notifyListeners();
        }, onError: (Object e) => debugPrint('Error loading employee: $e'));
  }

  /// The employee's accrued late/absence/missed check-out deductions for the pay
  /// period, or `null` when unavailable — the settings/employee haven't loaded
  /// yet, or the store has hidden the preview
  /// (`allowDisplayPreviewDeduction` = false). Callers hide their card on null.
  /// Recomputed on demand so it always reflects the latest attendance stream.
  DeductionBreakdown? get periodDeductions {
    final employee = _employee;
    final settings = _hrSettings;
    if (employee == null || settings == null) return null;
    if (!settings.allowDisplayPreviewDeduction) return null;
    return computePeriodDeductions(
      records: _history,
      monthlyBasicSalary: employee.basicSalary,
      currency: employee.currency,
      settings: settings,
      today: _now(),
      toStoreZone: _inStoreZone,
      dayMinutesOn: employee.overrideMinutesOn,
      yearLeaveRecords: _leaveRecords,
      employeeLeaveLimits: employee.leaveLimits,
      earlyLeaveDays: _earlyLeaveDays,
      holidayDays: _holidayDays,
    );
  }

  Future<void> _loadStoreTimezone() async {
    final identity = _identity;
    if (identity == null) return;

    try {
      final store = await _storeService.getStore(identity.storeId);
      _storeTimezone = store?.timezone;
      _checkInWindowEnabled = store?.checkInWindowEnabled ?? false;
      _checkInEarlyMinutes = store?.checkInEarlyMinutes ?? 60;
    } catch (e) {
      debugPrint('Error loading store timezone: $e');
    }
    if (_disposed) return;
    _updateTodayRecord();
    notifyListeners();
  }

  tz.Location get _storeLocation {
    final name = _storeTimezone;
    if (name != null && name.isNotEmpty) {
      try {
        return tz.getLocation(name);
      } catch (_) {
        // Unknown timezone name — fall through to the device timezone.
      }
    }
    try {
      return tz.local;
    } catch (_) {
      // Timezone database not initialized (e.g. in tests) — last resort.
      return tz.UTC;
    }
  }

  /// The current wall-clock time in the store's timezone.
  tz.TZDateTime _now() => tz.TZDateTime.from(_clock(), _storeLocation);

  /// Converts an absolute instant to the store's timezone.
  tz.TZDateTime _inStoreZone(DateTime instant) =>
      tz.TZDateTime.from(instant, _storeLocation);

  void _updateTodayRecord() {
    if (_history.isEmpty) {
      _todayRecord = null;
      return;
    }

    final now = _now();

    // Ignore records dated after right now — e.g. attendance placeholders
    // created for an approved future leave request. _history is already
    // ordered newest-first by `date`, so a future-dated record would
    // otherwise always outrank today's real check-in/check-out and mask
    // the employee's actual attendance state until that future date passes.
    final relevantHistory = _history.where(
      (r) => !_inStoreZone(r.date.toDate()).isAfter(now),
    );
    if (relevantHistory.isEmpty) {
      _todayRecord = null;
      return;
    }

    // A shift that is still open (and not yet stale) stays the active record
    // even when a newer record without a check-in exists — e.g. an overnight
    // shift started yesterday evening when today is a day off, leave, holiday
    // or absence. Otherwise today's record would mask the open shift and the
    // employee could not check out.
    final openShift = relevantHistory
        .where(
          (r) =>
              r.checkIn != null &&
              r.checkOut == null &&
              now.difference(r.checkIn!).inHours <= maxHoursBeforeStaleCheckIn,
        )
        .firstOrNull;
    final latest = openShift ?? relevantHistory.first;
    final recordDate = _inStoreZone(latest.date.toDate());
    final isTodayDate =
        recordDate.year == now.year &&
        recordDate.month == now.month &&
        recordDate.day == now.day;
    // If the latest record is still active (checked in but not checked out),
    // treat it as the current active record, even if it started yesterday.
    if (latest.checkIn != null && latest.checkOut == null) {
      // if miss check out and check in more than maxHoursBeforeStaleCheckIn hours
      final hoursSinceCheckIn = now.difference(latest.checkIn!).inHours;

      if (hoursSinceCheckIn > maxHoursBeforeStaleCheckIn) {
        // More than maxHoursBeforeStaleCheckIn hours since check-in
        // If they marked absent, leave, or day off today, they can't check in.
        if (isTodayDate &&
            (latest.status == AttendanceStatus.absent ||
                latest.status == AttendanceStatus.leave ||
                latest.status == AttendanceStatus.dayOff)) {
          _todayRecord = latest;
        } else {
          _todayRecord = null;
        }
      } else {
        _todayRecord = latest;
      }
    } else {
      if (latest.checkOut != null) {
        final hoursSinceCheckOut = now.difference(latest.checkOut!).inHours;
        if (hoursSinceCheckOut < minHoursBeforeNewCheckIn) {
          // Less than minHoursBeforeNewCheckIn hours since check-out
          _todayRecord = latest;
        } else {
          // More than minHoursBeforeNewCheckIn hours since check-out
          // If they marked absent, leave, or day off today, they can't check in.
          if (isTodayDate &&
              (latest.status == AttendanceStatus.absent ||
                  latest.status == AttendanceStatus.leave ||
                  latest.status == AttendanceStatus.dayOff)) {
            _todayRecord = latest;
          } else {
            _todayRecord = null;
          }
        }
      } else {
        // No checkOut time, so they are either still checked in (handled above)
        // or they were marked absent/leave (which has no checkIn/checkOut).
        if (isTodayDate) {
          _todayRecord = latest;
        } else {
          _todayRecord = null;
        }
      }
    }

    if (_todayRecord?.checkIn != null) {
      _optimisticTimer?.cancel();
      _optimisticTimer = null;
      _optimisticAttendanceId = null;
      _optimisticCheckInAt = null;
    }
    _lockCheckOut();
  }

  /// The store this employee belongs to, or null before auth is ready. Used by
  /// the QR scanner to check the scanned code targets the right store.
  String? get storeId => _identity?.storeId;

  /// The shift a check-in right now would belong to — yesterday's when it
  /// is still inside an overnight shift (e.g. 03:00 for 18:00-04:00).
  /// Follows any per-weekday hours (e.g. a Saturday half day).
  ShiftWindow? get currentShift => _employee?.shiftWindowAt(_now());

  /// The shift the current check-in belongs to (or would, if not checked in
  /// yet), like the check-out function.
  ShiftWindow? get _checkedInShift {
    final startedAt = checkInTime;
    return _employee?.shiftWindowAt(
      startedAt != null ? _inStoreZone(startedAt) : _now(),
    );
  }

  /// The current shift's start (`HH:mm`).
  String? get startWorkingTime => currentShift?.start;

  /// The current shift's end (`HH:mm`).
  String? get endWorkingTime => _checkedInShift?.end;

  /// Grace minutes after [startWorkingTime] before a check-in counts as late.
  int? get lateTime => _employee?.lateTime;

  /// Whether the employee may check in/out away from the store
  /// (`allowCheckinRemote`). The backend already skips its geofence for them.
  bool get canAttendRemotely => _employee?.allowCheckinRemote == true;

  /// Whether check-in/out should go through a QR scan of the store's posted
  /// code. True only when the master feature flag is on and the store has
  /// opted into [AttendanceMethod.qr]; otherwise the plain button is used.
  /// Remote employees always get the button, since scanning the posted code
  /// would require them to be on-site.
  bool get usesQrAttendance =>
      FeatureFlags.enableQrAttendance &&
      _hrSettings?.attendanceMethod == AttendanceMethod.qr &&
      !canAttendRemotely;

  /// Whether the employee must attach a camera photo when checking in/out. True
  /// only when the master feature flag is on and the store has opted into
  /// [HrSettings.requirePhotoOnAttendance].
  bool get requiresAttendancePhoto =>
      FeatureFlags.enableAttendancePhoto &&
      (_hrSettings?.requirePhotoOnAttendance ?? false);

  /// Launches the camera and returns the captured photo bytes, or null if the
  /// employee cancelled. Exposed so the check-in card can capture before
  /// calling [checkIn]/[checkOut].
  Future<Uint8List?> capturePhoto() => _photoService.capture();

  bool get isOnLeave => _todayRecord?.status == AttendanceStatus.leave;

  /// Absent and unable to check in, including an auto-absent: past the
  /// store's grace period only a manager can check the employee in.
  bool get isAbsent => _todayRecord?.status == AttendanceStatus.absent;
  bool get isDayOff => _todayRecord?.status == AttendanceStatus.dayOff;
  AttendanceRecord? get todayRecord => _todayRecord;

  bool get isCheckedIn {
    // A queued (offline) action is the freshest intent until it syncs.
    final pending = _latestPending;
    if (pending != null) {
      return pending.kind == PendingAttendanceKind.checkIn;
    }
    final record = _todayRecord;
    if (record?.checkIn != null) {
      return record!.checkOut == null;
    }
    return _optimisticCheckInAt != null;
  }

  DateTime? get checkInTime {
    final pending = _latestPending;
    if (pending?.kind == PendingAttendanceKind.checkIn) {
      return pending!.eventTime;
    }
    // A pending check-out keeps the existing check-in time visible.
    return _todayRecord?.checkIn ?? _optimisticCheckInAt;
  }

  DateTime? get checkOutTime {
    final pending = _latestPending;
    if (pending?.kind == PendingAttendanceKind.checkOut) {
      return pending!.eventTime;
    }
    return _todayRecord?.checkOut;
  }

  List<AttendanceRecord> get attendanceRecords => _history;

  List<AttendanceRecord> getRecordsForDay(DateTime day) {
    return _history.where((r) {
      final rDate = r.date.toDate();
      return rDate.year == day.year &&
          rDate.month == day.month &&
          rDate.day == day.day;
    }).toList();
  }

  /// Whether checking in now would be recorded as Late — past the current
  /// shift's start plus the grace period. Matches the check-in function, so
  /// a 03:00 check-in for an 18:00-04:00 shift is late.
  bool get isLateCheckIn {
    final start = currentShift?.scheduledStart;
    if (start == null) return false;
    return _now().isAfter(start.add(Duration(minutes: lateTime ?? 0)));
  }

  /// Whether checking out now would be recorded as early — before the
  /// checked-in shift's end (the next day for an overnight shift) minus the
  /// grace period. Matches the check-out function.
  bool get isEarlyCheckOut {
    final end = _checkedInShift?.scheduledEnd;
    if (end == null) return false;
    return _now().isBefore(end.subtract(Duration(minutes: lateTime ?? 0)));
  }

  /// Whether the store's check-in window lets the employee check in now.
  /// Always open when the store hasn't enabled the window.
  CheckInAvailability get checkInAvailability {
    if (!_checkInWindowEnabled) return CheckInAvailability.open;
    return currentShift?.checkInAvailability(_now(), _checkInEarlyMinutes) ??
        CheckInAvailability.open;
  }

  /// When the check-in window opens (if not yet open) or when the shift ended
  /// (if past it); null while the window is open.
  DateTime? get checkInWindowTime {
    final shift = currentShift;
    return switch (checkInAvailability) {
      CheckInAvailability.open => null,
      CheckInAvailability.notYetOpen => shift?.checkInOpensAt(
        _checkInEarlyMinutes,
      ),
      CheckInAvailability.shiftEnded => shift?.scheduledEnd,
    };
  }

  Future<CheckInResult?> checkIn({
    String? lateCheckInNote,
    String? earlyCheckOutNote,
    String? leaveNote,
    String? absentNote,
    String? qrToken,
    Uint8List? photoBytes,
  }) async {
    if (_isActionLoading) return null;
    final identity = _identity;
    if (identity == null) return null;

    // Refuse outside the store's check-in window here rather than letting the
    // backend reject it — or worse, queuing it offline to fail on sync.
    final availability = checkInAvailability;
    final windowTime = checkInWindowTime;
    if (availability != CheckInAvailability.open && windowTime != null) {
      throw CheckInWindowClosedException(availability, windowTime);
    }

    _isActionLoading = true;
    notifyListeners();
    try {
      // Capture the real tap time up front so an offline replay records when
      // the employee actually checked in, not when the queue drains.
      final eventAt = _clock();
      // Reserve the queue id now so a captured photo is keyed to the same
      // action whether it's sent immediately or replayed later from the queue.
      final localId = _newLocalId();
      final coords = await _tryGetCoords('check-in');
      // The backend rejects a remote check-in without coordinates; fail here
      // so the employee can turn location on, rather than queuing an action
      // that would be rejected when it syncs.
      if (coords == null && canAttendRemotely) {
        throw const LocationRequiredException();
      }

      // Persist the photo locally first so it survives an offline replay
      // (and app restarts) and can be uploaded on sync.
      final photoPath = await _savePhoto(localId, photoBytes);

      final online = await _syncService.isOnline();
      if (online) {
        // Upload the photo before the check-in call so its URL can be recorded
        // on the attendance document. A failed upload (usually network) falls
        // back to the offline queue rather than surfacing as an error.
        String? photoUrl;
        var uploadFailed = false;
        if (photoPath != null) {
          try {
            photoUrl = await _photoService.uploadFromPath(
              storeId: identity.storeId,
              employeeId: identity.employeeId,
              path: photoPath,
              isCheckIn: true,
              eventAtMs: eventAt.millisecondsSinceEpoch,
            );
          } catch (e) {
            uploadFailed = true;
            debugPrint('Check-in photo upload failed, queuing offline: $e');
          }
        }

        if (!uploadFailed) {
          try {
            final result = await _attendanceService.checkIn(
              storeId: identity.storeId,
              employeeId: identity.employeeId,
              latitude: coords?.latitude,
              longitude: coords?.longitude,
              accuracyMeters: coords?.accuracyMeters,
              lateCheckInNote: lateCheckInNote,
              earlyCheckOutNote: earlyCheckOutNote,
              leaveNote: leaveNote,
              absentNote: absentNote,
              qrToken: qrToken,
              checkInPhotoUrl: photoUrl,
              clientCheckInAt: eventAt.millisecondsSinceEpoch,
            );

            if (result.success && !result.alreadyCheckedIn) {
              _optimisticAttendanceId = result.attendanceId;
              _optimisticCheckInAt = eventAt;
              _optimisticTimer?.cancel();
              _optimisticTimer = Timer(optimisticTimeout, () {
                if (_optimisticCheckInAt != null &&
                    _todayRecord?.checkIn == null) {
                  _optimisticCheckInAt = null;
                  _optimisticAttendanceId = null;
                  if (!_disposed) notifyListeners();
                }
              });
              if (!_disposed) notifyListeners();
            }
            if (result.success) _lockCheckOut();
            // The photo is now uploaded and recorded; drop the local copy.
            await _photoService.deletePending(photoPath);
            return result;
          } catch (e) {
            // Permanent errors (geofence, scheduled-off, auth) must surface so
            // the employee sees why; only transient/network failures fall back
            // to the offline queue.
            if (!isTransientAttendanceError(e)) {
              await _photoService.deletePending(photoPath);
              rethrow;
            }
            debugPrint('Check-in call failed transiently, queuing offline: $e');
          }
        }
      }

      await _enqueueAction(
        PendingAttendanceAction(
          localId: localId,
          kind: PendingAttendanceKind.checkIn,
          storeId: identity.storeId,
          employeeId: identity.employeeId,
          clientEventAt: eventAt.millisecondsSinceEpoch,
          latitude: coords?.latitude,
          longitude: coords?.longitude,
          accuracyMeters: coords?.accuracyMeters,
          lateCheckInNote: lateCheckInNote,
          earlyCheckOutNote: earlyCheckOutNote,
          leaveNote: leaveNote,
          absentNote: absentNote,
          qrToken: qrToken,
          photoPath: photoPath,
        ),
      );
      _lockCheckOut();
      return CheckInResult.queued();
    } finally {
      _isActionLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  /// Persists a captured attendance photo to a local file keyed by [localId],
  /// returning its path (null when there's no photo or persistence failed).
  Future<String?> _savePhoto(String localId, Uint8List? bytes) async {
    if (bytes == null) return null;
    try {
      return await _photoService.savePending(localId, bytes);
    } catch (e) {
      debugPrint('Could not persist attendance photo: $e');
      return null;
    }
  }

  Future<CheckOutResult?> checkOut({
    String? lateCheckInNote,
    String? earlyCheckOutNote,
    String? leaveNote,
    String? absentNote,
    String? qrToken,
    Uint8List? photoBytes,
  }) async {
    if (_isActionLoading || isCheckOutLocked) return null;
    final identity = _identity;
    if (identity == null) return null;

    // The server attendance id when the open record already synced. Null while
    // the matching check-in is itself still queued — the backend then resolves
    // the open record from employeeId on replay.
    final attendanceId = _todayRecord?.id ?? _optimisticAttendanceId;
    // Nothing to check out of unless we're checked in (a queued check-in
    // counts, via isCheckedIn) or we have a concrete record id.
    if (attendanceId == null && !isCheckedIn) return null;

    _isActionLoading = true;
    notifyListeners();
    try {
      final eventAt = DateTime.now();
      final localId = _newLocalId();
      final coords = await _tryGetCoords('check-out');
      if (coords == null && canAttendRemotely) {
        throw const LocationRequiredException();
      }

      final photoPath = await _savePhoto(localId, photoBytes);

      final online = await _syncService.isOnline();
      // Only call directly when online AND the record already has a server id;
      // otherwise queue it so the syncer replays check-in → check-out in order.
      if (online && attendanceId != null) {
        String? photoUrl;
        var uploadFailed = false;
        if (photoPath != null) {
          try {
            photoUrl = await _photoService.uploadFromPath(
              storeId: identity.storeId,
              employeeId: identity.employeeId,
              path: photoPath,
              isCheckIn: false,
              eventAtMs: eventAt.millisecondsSinceEpoch,
            );
          } catch (e) {
            uploadFailed = true;
            debugPrint('Check-out photo upload failed, queuing offline: $e');
          }
        }

        if (!uploadFailed) {
          try {
            final result = await _attendanceService.checkOut(
              storeId: identity.storeId,
              attendanceId: attendanceId,
              employeeId: identity.employeeId,
              latitude: coords?.latitude,
              longitude: coords?.longitude,
              accuracyMeters: coords?.accuracyMeters,
              lateCheckInNote: lateCheckInNote,
              earlyCheckOutNote: earlyCheckOutNote,
              leaveNote: leaveNote,
              absentNote: absentNote,
              qrToken: qrToken,
              checkOutPhotoUrl: photoUrl,
              clientCheckOutAt: eventAt.millisecondsSinceEpoch,
            );

            if (result.success && !result.alreadyCheckedOut) {
              _optimisticAttendanceId = result.attendanceId;
              _optimisticCheckInAt = null;
              _optimisticTimer?.cancel();
              if (!_disposed) notifyListeners();
            }
            await _photoService.deletePending(photoPath);
            return result;
          } catch (e) {
            if (!isTransientAttendanceError(e)) {
              await _photoService.deletePending(photoPath);
              rethrow;
            }
            debugPrint(
              'Check-out call failed transiently, queuing offline: $e',
            );
          }
        }
      }

      await _enqueueAction(
        PendingAttendanceAction(
          localId: localId,
          kind: PendingAttendanceKind.checkOut,
          storeId: identity.storeId,
          employeeId: identity.employeeId,
          clientEventAt: eventAt.millisecondsSinceEpoch,
          attendanceId: attendanceId,
          latitude: coords?.latitude,
          longitude: coords?.longitude,
          accuracyMeters: coords?.accuracyMeters,
          lateCheckInNote: lateCheckInNote,
          earlyCheckOutNote: earlyCheckOutNote,
          leaveNote: leaveNote,
          absentNote: absentNote,
          qrToken: qrToken,
          photoPath: photoPath,
        ),
      );
      return CheckOutResult.queued();
    } finally {
      _isActionLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<LocationCoords?> _tryGetCoords(String context) async {
    try {
      return await _locationService.getCurrentCoords();
    } catch (e) {
      debugPrint('Location error during $context: $e');
      return null;
    }
  }

  Future<void> _enqueueAction(PendingAttendanceAction action) async {
    await _queue.enqueue(action);
    // Attempt an immediate drain in case connectivity has since returned; the
    // syncer is a no-op when truly offline and retries on the next reconnect.
    unawaited(_syncService.sync());
  }

  @override
  void dispose() {
    _disposed = true;
    _optimisticTimer?.cancel();
    _checkOutLockTimer?.cancel();
    _historySub?.cancel();
    _leaveRecordsSub?.cancel();
    _earlyLeaveSub?.cancel();
    _settingsSub?.cancel();
    _employeeSub?.cancel();
    _queue.removeListener(_onQueueChanged);
    _syncService.dispose();
    super.dispose();
  }
}
