import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:kottra_app/models/app_user.dart';
import 'package:kottra_app/models/hr_employee.dart';
import 'package:kottra_app/config/feature_flags.dart';
import 'package:kottra_app/models/daily_expenses.dart';
import 'package:kottra_app/models/daily_sales.dart';
import 'package:kottra_app/models/early_leave_request.dart';
import 'package:kottra_app/models/late_excuse_request.dart';
import 'package:kottra_app/models/leave_request.dart';
import 'package:kottra_app/models/salary_advance.dart';
import 'package:kottra_app/models/staff_coverage.dart';
import 'package:kottra_app/services/actor_name_service.dart';
import 'package:kottra_app/services/attendance_service.dart';
import 'package:kottra_app/services/employee_service.dart';
import 'package:kottra_app/services/early_leave_service.dart';
import 'package:kottra_app/services/late_excuse_service.dart';
import 'package:kottra_app/services/leave_service.dart';
import 'package:kottra_app/services/notification_service.dart';
import 'package:kottra_app/services/salary_advance_service.dart';
import 'package:kottra_app/services/store_report_service.dart';
import 'package:kottra_app/services/store_service.dart';
import 'package:kottra_app/services/user_service.dart';
import 'package:kottra_app/view_models/attendance_view_model.dart'
    hide LeaveType;
import 'package:kottra_app/view_models/daily_report_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The sections of the management Requests tab, in display order.
enum RequestsSection {
  leave,
  late,
  earlyLeave,
  advance;

  /// The sections whose feature is turned on.
  static List<RequestsSection> get enabled => [
    leave,
    late,
    if (FeatureFlags.enableEarlyLeave) earlyLeave,
    if (FeatureFlags.enableSalaryAdvance) advance,
  ];
}

/// Backs the management dashboard for a single store the manager/owner selected.
/// Streams that store's attendance (for a chosen day), leave requests,
/// late-excuse requests and salary advances, and exposes the approve/reject
/// actions. When the signed-in user is linked to an employee record in this
/// store (`hr_employees.userId`), also exposes [selfAttendance] so they can
/// check in/out as themself.
class StoreManagementViewModel extends ChangeNotifier {
  StoreManagementViewModel({
    required this.membership,
    FirebaseAuth? firebaseAuth,
    AttendanceService? attendanceService,
    LeaveService? leaveService,
    LateExcuseService? lateExcuseService,
    EarlyLeaveService? earlyLeaveService,
    SalaryAdvanceService? advanceService,
    UserService? userService,
    EmployeeService? employeeService,
    ActorNameService? actorNameService,
    StoreReportService? reportService,
    AttendanceViewModel Function(({String storeId, String employeeId}))?
    selfAttendanceFactory,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _attendanceService = attendanceService ?? AttendanceService(),
       _leaveService = leaveService ?? LeaveService(),
       _lateExcuseService = lateExcuseService ?? LateExcuseService(),
       _earlyLeaveService = earlyLeaveService ?? EarlyLeaveService(),
       _advanceService = advanceService ?? SalaryAdvanceService(),
       _userService = userService ?? UserService(),
       _employeeService = employeeService ?? EmployeeService(),
       _actorNames = actorNameService ?? ActorNameService.instance,
       _selfAttendanceFactory =
           selfAttendanceFactory ??
           ((identity) => AttendanceViewModel(identity: identity)) {
    _selectedDate = _startOfToday();
    _homeDate = _selectedDate;
    if (DailyReportViewModel.canView(membership.userRole)) {
      final reports = reportService ?? StoreReportService();
      if (FeatureFlags.enableDailySales) {
        _dailySales = DailyReportViewModel(
          date: _homeDate,
          load: (date) => reports.getDailySales(storeId, date),
        );
      }
      if (FeatureFlags.enableDailyExpenses) {
        _dailyExpenses = DailyReportViewModel(
          date: _homeDate,
          load: (date) => reports.getDailyExpenses(storeId, date),
        );
      }
    }
    _displayName = _firebaseAuth.currentUser?.displayName;
    _loadNotificationPref();
    _subscribeUser();
    _subscribeAttendance();
    _subscribeHome();
    _scheduleMidnight();
    _subscribeEmployees();
    _subscribeLeaves();
    _subscribeLateExcuses();
    if (FeatureFlags.enableEarlyLeave) _subscribeEarlyLeave();
    _subscribeAdvances();
    _subscribeLinkedEmployee();
  }

  final StoreMembership membership;
  final FirebaseAuth _firebaseAuth;
  final AttendanceService _attendanceService;
  final LeaveService _leaveService;
  final LateExcuseService _lateExcuseService;
  final EarlyLeaveService _earlyLeaveService;
  final SalaryAdvanceService _advanceService;
  final UserService _userService;
  final EmployeeService _employeeService;
  final ActorNameService _actorNames;
  final AttendanceViewModel Function(({String storeId, String employeeId}))
  _selfAttendanceFactory;

  String get storeId => membership.storeId;
  String? get storeName => membership.storeName;
  String get roleLabel => membership.userRole.displayName;

  // ── Profile ───────────────────────────────────────────────────────────────

  static const String _notifPrefKey = 'manager_request_notifications';

  StreamSubscription<AppUser?>? _userSub;
  String? _displayName;
  String? _email;
  String? _photoUrl;
  Uint8List? _photoBytes;
  bool _requestNotificationsEnabled = true;
  bool _isUploadingPhoto = false;

  /// The avatar's network URL, when the stored photo is a Storage download URL.
  /// Null when there's no photo or the stored value is a legacy base64 image.
  String? get photoUrl => _photoUrl;

  /// The avatar's decoded bytes, when the stored photo is a legacy base64 image
  /// (written by older POS/admin builds). Null when it's a URL or absent.
  Uint8List? get photoBytes => _photoBytes;

  bool get isUploadingPhoto => _isUploadingPhoto;

  /// The manager's shown name: their `users/{uid}` display name, else the email
  /// prefix, else a generic label.
  String get managerName {
    final name = _displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = managerEmail;
    return email.isNotEmpty ? email.split('@').first : 'User';
  }

  String get managerEmail => _email ?? _firebaseAuth.currentUser?.email ?? '';

  /// Streams the signed-in manager's root `users/{uid}` document for their name
  /// and profile photo.
  void _subscribeUser() {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) return;
    _userSub = _userService.streamUser(uid).listen((user) {
      if (user == null) return;
      _displayName = user.displayName ?? _displayName;
      _email = user.email ?? _email;
      if (!_isUploadingPhoto) {
        _applyPhoto(user.imageThumbnail ?? user.imageUrl);
      }
      notifyListeners();
    }, onError: (Object e) => debugPrint('Error streaming user: $e'));
  }

  /// Resolves a stored photo [value] into either a network URL or decoded
  /// bytes. New photos are Storage download URLs; older POS/admin builds stored
  /// the image inline as a base64 data URI — both are supported here.
  void _applyPhoto(String? value) {
    if (value == null || value.isEmpty) {
      _photoUrl = null;
      _photoBytes = null;
    } else if (value.startsWith('http')) {
      _photoUrl = _resolveEmulatorUrl(value);
      _photoBytes = null;
    } else {
      _photoUrl = null;
      _photoBytes = _decodeImage(value);
    }
  }

  /// Whether the manager wants to be notified when employees submit requests.
  bool get requestNotificationsEnabled => _requestNotificationsEnabled;

  Future<void> _loadNotificationPref() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _requestNotificationsEnabled = prefs.getBool(_notifPrefKey) ?? true;
      _remindersEnabled = prefs.getBool(_remindersPrefKey) ?? false;
      _leaveNotificationsEnabled = prefs.getBool(_leaveNotifPrefKey) ?? true;
    } catch (e) {
      debugPrint('Error loading manager notification pref: $e');
    }
    NotificationService.instance.leaveNotificationsEnabled =
        _leaveNotificationsEnabled;
    if (_disposed) return;
    notifyListeners();
    // The linked employee may have loaded before the prefs did.
    _scheduleOwnReminders();
  }

  Future<void> toggleRequestNotifications(bool value) async {
    _requestNotificationsEnabled = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_notifPrefKey, value);
    } catch (e) {
      debugPrint('Error saving manager notification pref: $e');
    }
  }

  // The manager's own attendance notifications, shown when they're linked to
  // an employee record. Same device-level keys as the employee profile, since
  // reminders are scheduled per device.
  static const String _remindersPrefKey = 'attendance_reminders';
  static const String _leaveNotifPrefKey = 'leave_notifications';

  bool _remindersEnabled = false;
  bool _leaveNotificationsEnabled = true;

  /// Whether daily check-in/out reminders are on for the linked employee.
  bool get remindersEnabled => _remindersEnabled;

  /// Whether pushes about the manager's own leave requests are shown.
  bool get leaveNotificationsEnabled => _leaveNotificationsEnabled;

  Future<void> toggleReminders(bool value) async {
    _remindersEnabled = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_remindersPrefKey, value);
    } catch (e) {
      debugPrint('Error saving reminder pref: $e');
    }
    if (_disposed) return;
    if (value) {
      await NotificationService.instance.requestPermissions();
      await _scheduleOwnReminders();
    } else {
      await NotificationService.instance.cancelAllReminders();
    }
  }

  Future<void> toggleLeaveNotifications(bool value) async {
    _leaveNotificationsEnabled = value;
    NotificationService.instance.leaveNotificationsEnabled = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_leaveNotifPrefKey, value);
    } catch (e) {
      debugPrint('Error saving leave notification pref: $e');
    }
  }

  /// (Re)schedules reminders on the linked employee's hours when enabled.
  Future<void> _scheduleOwnReminders() async {
    final employee = _linkedEmployee;
    if (!_remindersEnabled || employee == null) return;
    try {
      await NotificationService.instance.scheduleAttendanceReminders(
        employee.reminderHours,
      );
    } catch (e) {
      debugPrint('Error scheduling attendance reminders: $e');
    }
  }

  String? get _uid => _firebaseAuth.currentUser?.uid;

  /// Updates the manager's display name on their `users/{uid}` document (and
  /// their Firebase Auth profile, to keep them in sync).
  Future<void> updateDisplayName(String name) async {
    final uid = _uid;
    final trimmed = name.trim();
    if (uid == null || trimmed.isEmpty) return;
    await _userService.updateUser(uid, {'displayName': trimmed});
    await _firebaseAuth.currentUser?.updateDisplayName(trimmed);
    _displayName = trimmed;
    notifyListeners();
  }

  /// Sets the manager's profile photo. Compresses [imageBytes] to a full image
  /// and a thumbnail, uploads both to Cloud Storage under `users/{uid}/…`, and
  /// writes their download URLs to the `users/{uid}` document's `imageUrl` /
  /// `imageThumbnail`.
  Future<void> updateProfilePhoto(Uint8List imageBytes) async {
    final uid = _uid;
    if (uid == null) return;

    _isUploadingPhoto = true;
    notifyListeners();
    try {
      final full = await _compress(imageBytes, 720, 80);
      final thumb = await _compress(imageBytes, 256, 70);

      final imageUrl = await _upload('users/$uid/profile.jpg', full);
      final thumbnail = await _upload('users/$uid/profile_thumb.jpg', thumb);

      await _userService.updateUser(uid, {
        'imageUrl': imageUrl,
        'imageThumbnail': thumbnail,
      });
      _applyPhoto(thumbnail);
    } finally {
      _isUploadingPhoto = false;
      notifyListeners();
    }
  }

  /// Uploads [bytes] as a JPEG to [path] in Cloud Storage and returns its
  /// download URL, canonicalized for storage.
  Future<String> _upload(String path, Uint8List bytes) async {
    final ref = FirebaseStorage.instance.ref().child(path);
    final task = await ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return _canonicalizeUploadUrl(await task.ref.getDownloadURL());
  }

  /// Against the Storage emulator on Android, `getDownloadURL` returns a
  /// `10.0.2.2` host. Persisting that would make the URL unreachable from iOS
  /// and the web. Store the canonical `localhost` form instead and let
  /// [_resolveEmulatorUrl] rewrite it back to `10.0.2.2` per-platform on read.
  /// In release (real Storage) this is a no-op.
  String _canonicalizeUploadUrl(String url) =>
      url.replaceFirst('10.0.2.2', 'localhost');

  /// Compresses [source] to a square JPEG of [size]px at [quality].
  Future<Uint8List> _compress(Uint8List source, int size, int quality) async {
    final jpeg = await FlutterImageCompress.compressWithList(
      source,
      minWidth: size,
      minHeight: size,
      quality: quality,
    );
    if (jpeg.isEmpty) {
      throw Exception('Image compression produced no output.');
    }
    return jpeg;
  }

  /// Decodes a legacy base64 image (with or without a `data:` URI prefix) to
  /// bytes. Returns null for empty/invalid input.
  Uint8List? _decodeImage(String? value) {
    if (value == null || value.isEmpty) return null;
    try {
      final comma = value.indexOf(',');
      final b64 = comma >= 0 ? value.substring(comma + 1) : value;
      return base64Decode(b64);
    } catch (e) {
      debugPrint('Error decoding profile image: $e');
      return null;
    }
  }

  /// In debug on Android, the Storage emulator returns `localhost`/`127.0.0.1`
  /// URLs the emulator can't reach — they must use `10.0.2.2`.
  String? _resolveEmulatorUrl(String? url) {
    if (url == null) return null;
    if (kDebugMode && defaultTargetPlatform == TargetPlatform.android) {
      return url
          .replaceFirst('localhost', '10.0.2.2')
          .replaceFirst('127.0.0.1', '10.0.2.2');
    }
    return url;
  }

  // ── Own attendance ────────────────────────────────────────────────────────

  StreamSubscription<HREmployee?>? _linkedEmployeeSub;
  AttendanceViewModel? _selfAttendance;
  HREmployee? _linkedEmployee;
  String? _fcmTokenSyncedFor;

  /// Check-in/out state for the signed-in user's own employee record, or null
  /// when they aren't linked to an active employee in this store.
  AttendanceViewModel? get selfAttendance => _selfAttendance;

  /// Watches for an active employee record linked to the signed-in user and
  /// (re)creates [selfAttendance] for it, so linking/unlinking in the admin app
  /// shows or hides the check-in card live.
  void _subscribeLinkedEmployee() {
    final uid = _uid;
    if (uid == null) return;
    _linkedEmployeeSub = _employeeService
        .streamEmployeeByUserId(storeId, uid)
        .listen(
          (employee) {
            final active =
                employee != null && employee.status == EmployeeStatus.active
                ? employee
                : null;
            final employeeId = active?.id;
            final wasLinked = _linkedEmployee != null;
            _linkedEmployee = active;
            if (active != null) {
              // Hours may have changed in the POS; keep reminders current.
              _scheduleOwnReminders();
              _syncFcmToken(active);
            } else if (wasLinked && _remindersEnabled) {
              NotificationService.instance.cancelAllReminders();
            }
            if (employeeId == _selfAttendanceEmployeeId) return;
            _selfAttendance?.dispose();
            _selfAttendance = employeeId == null
                ? null
                : _selfAttendanceFactory((
                    storeId: storeId,
                    employeeId: employeeId,
                  ));
            _selfAttendanceEmployeeId = employeeId;
            notifyListeners();
          },
          onError: (Object e) =>
              debugPrint('Error streaming linked employee: $e'),
        );
  }

  String? _selfAttendanceEmployeeId;

  /// Points the linked employee record's `fcmToken` at this device, so the
  /// manager receives pushes about their own requests (e.g. leave decisions).
  /// Mirrors what the employee login does in MainViewModel.
  Future<void> _syncFcmToken(HREmployee employee) async {
    if (_fcmTokenSyncedFor == employee.id) return;
    _fcmTokenSyncedFor = employee.id;
    try {
      final token = await NotificationService.instance.getFcmToken();
      if (token != null && employee.fcmToken != token) {
        await _employeeService.updateEmployee(storeId, employee.id, {
          'fcmToken': token,
        });
      }
    } catch (e) {
      debugPrint('Error updating FCM token: $e');
    }
  }

  // ── Bottom-nav ────────────────────────────────────────────────────────────

  int _navIndex = 0;
  int get navIndex => _navIndex;
  void setNavIndex(int index) {
    if (_navIndex == index) return;
    _navIndex = index;
    notifyListeners();
  }

  RequestsSection _requestsSection = RequestsSection.leave;

  /// The section showing on the Requests tab.
  RequestsSection get requestsSection => _requestsSection;

  /// Records the section the user moved to on the Requests tab itself. Doesn't
  /// notify, as that tab is already showing it.
  void onRequestsSectionChanged(RequestsSection section) {
    _requestsSection = section;
  }

  /// Opens the Requests tab on [section].
  void openRequests(RequestsSection section) {
    _requestsSection = section;
    _navIndex = 2;
    notifyListeners();
  }

  // ── Attendance ────────────────────────────────────────────────────────────

  StreamSubscription<List<AttendanceRecord>>? _attendanceSub;
  late DateTime _selectedDate;
  List<AttendanceRecord> _attendance = const [];
  bool _attendanceLoading = true;

  DateTime get selectedDate => _selectedDate;
  List<AttendanceRecord> get attendance => _attendance;
  bool get attendanceLoading => _attendanceLoading;

  // ── Home stat row ──────────────────────────────────────────────────────
  //
  // Home has its own day, apart from the one picked on the Attendance tab.
  // It starts on today and the manager can change it from Home.

  StreamSubscription<List<AttendanceRecord>>? _homeSub;
  Timer? _midnightTimer;
  late DateTime _homeDate;

  /// POS sales on [homeDate], or null when the user's role can't see them.
  DailyReportViewModel<DailySalesReport>? get dailySales => _dailySales;
  DailyReportViewModel<DailySalesReport>? _dailySales;

  /// POS expenses on [homeDate], or null when the user's role can't see them.
  DailyReportViewModel<DailyExpensesReport>? get dailyExpenses =>
      _dailyExpenses;
  DailyReportViewModel<DailyExpensesReport>? _dailyExpenses;

  /// Reloads the reports, which don't update on their own.
  void refreshDailyReports() {
    _dailySales?.refresh();
    _dailyExpenses?.refresh();
  }

  List<AttendanceRecord> _homeAttendance = const [];
  bool _homeLoading = true;

  DateTime get homeDate => _homeDate;
  bool get homeLoading => _homeLoading;

  /// Whether Home shows today, so "on shift" means still working rather than
  /// never checked out.
  bool get isHomeDateToday => _homeDate == _startOfToday();

  // A late arrival still counts as showing up, so present includes late.
  int get presentCount => _homeAttendance
      .where(
        (r) =>
            r.status == AttendanceStatus.present ||
            r.status == AttendanceStatus.late,
      )
      .length;
  int get lateCount => _homeCount(AttendanceStatus.late);
  int get absentCount => _homeCount(AttendanceStatus.absent);
  int get leaveCount => _homeCount(AttendanceStatus.leave);
  int get dayOffCount => _homeCount(AttendanceStatus.dayOff);
  int get holidayCount => _homeCount(AttendanceStatus.holiday);

  int _homeCount(AttendanceStatus status) =>
      _homeAttendance.where((r) => r.status == status).length;

  void setHomeDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (normalized == _homeDate) return;
    _homeDate = normalized;
    _dailySales?.setDate(normalized);
    _dailyExpenses?.setDate(normalized);
    _subscribeHome();
    notifyListeners();
  }

  void _subscribeHome() {
    _homeSub?.cancel();
    _homeLoading = true;
    _homeSub = _attendanceService
        .streamStoreAttendanceByDate(storeId, _homeDate)
        .listen(
          (records) {
            _homeAttendance = records;
            _homeLoading = false;
            notifyListeners();
          },
          onError: (Object e) {
            debugPrint('Error streaming Home attendance: $e');
            _homeLoading = false;
            notifyListeners();
          },
        );
  }

  /// At each midnight, moves Home to the new day if it was showing today, so
  /// a dashboard left open overnight stays on today.
  void _scheduleMidnight() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = Timer(nextMidnight.difference(now), () {
      final yesterday = DateTime(
        nextMidnight.year,
        nextMidnight.month,
        nextMidnight.day - 1,
      );
      if (_homeDate == yesterday) setHomeDate(nextMidnight);
      _scheduleMidnight();
    });
  }

  // ── Staff coverage ─────────────────────────────────────────────────────────

  StreamSubscription<List<HREmployee>>? _employeesSub;
  List<HREmployee> _employees = const [];
  bool _employeesLoading = true;

  bool get employeesLoading => _employeesLoading;

  /// Active staff checked in, not checked in and on shift on [homeDate].
  StaffCoverage get staffCoverage =>
      StaffCoverage.compute(_employees, _homeAttendance);

  // All employees, filtered to active in [StaffCoverage]: the status filter
  // plus name ordering in streamActiveEmployees needs a composite index.
  void _subscribeEmployees() {
    _employeesSub?.cancel();
    _employeesSub = _employeeService
        .streamAllEmployees(storeId)
        .listen(
          (employees) {
            _employees = employees;
            _employeesLoading = false;
            notifyListeners();
          },
          onError: (Object e) {
            debugPrint('Error streaming store employees: $e');
            _employeesLoading = false;
            notifyListeners();
          },
        );
  }

  void setSelectedDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    if (normalized == _selectedDate) return;
    _selectedDate = normalized;
    _subscribeAttendance();
  }

  void _subscribeAttendance() {
    _attendanceSub?.cancel();
    _attendanceLoading = true;
    notifyListeners();
    _attendanceSub = _attendanceService
        .streamStoreAttendanceByDate(storeId, _selectedDate)
        .listen(
          (records) {
            _attendance = records;
            _attendanceLoading = false;
            notifyListeners();
          },
          onError: (Object e) {
            debugPrint('Error streaming store attendance: $e');
            _attendanceLoading = false;
            notifyListeners();
          },
        );
  }

  // ── Leave requests ──────────────────────────────────────────────────────────

  StreamSubscription<List<LeaveRequest>>? _leaveSub;
  List<LeaveRequest> _leaves = const [];
  bool _leavesLoading = true;

  List<LeaveRequest> get leaves => _leaves;
  bool get leavesLoading => _leavesLoading;
  int get pendingLeaveCount =>
      _leaves.where((l) => l.status == LeaveStatus.pending).length;

  void _subscribeLeaves() {
    _leaveSub?.cancel();
    _leaveSub = _leaveService
        .streamStoreLeaves(storeId)
        .listen(
          (leaves) {
            _leaves = leaves;
            _leavesLoading = false;
            notifyListeners();
          },
          onError: (Object e) {
            debugPrint('Error streaming store leaves: $e');
            _leavesLoading = false;
            notifyListeners();
          },
        );
  }

  /// Approves or rejects [request]. When approving with a [leaveType] that
  /// differs from the requested one, the type is changed in the same write.
  Future<void> actionLeave(
    LeaveRequest request,
    LeaveStatus status, {
    String? reason,
    LeaveType? leaveType,
  }) async {
    final changeType =
        status == LeaveStatus.approved &&
        leaveType != null &&
        leaveType != request.type;
    await _leaveService.setLeaveStatus(
      storeId: storeId,
      requestId: request.id,
      status: status,
      actionedBy: _actorId,
      actionReason: reason,
      leaveType: changeType ? leaveType : null,
      requestedLeaveType: changeType
          ? (request.requestedType ?? request.type)
          : null,
    );
  }

  // ── Late-excuse requests ─────────────────────────────────────────────────────

  StreamSubscription<List<LateExcuseRequest>>? _lateSub;
  List<LateExcuseRequest> _lateExcuses = const [];
  bool _lateExcusesLoading = true;

  List<LateExcuseRequest> get lateExcuses => _lateExcuses;
  bool get lateExcusesLoading => _lateExcusesLoading;
  int get pendingLateExcuseCount =>
      _lateExcuses.where((r) => r.status == LateExcuseStatus.pending).length;

  void _subscribeLateExcuses() {
    _lateSub?.cancel();
    _lateSub = _lateExcuseService
        .streamStoreRequests(storeId)
        .listen(
          (requests) {
            _lateExcuses = requests;
            _lateExcusesLoading = false;
            notifyListeners();
          },
          onError: (Object e) {
            debugPrint('Error streaming store late excuses: $e');
            _lateExcusesLoading = false;
            notifyListeners();
          },
        );
  }

  Future<void> actionLateExcuse(
    LateExcuseRequest request,
    LateExcuseStatus status, {
    String? reason,
  }) async {
    await _lateExcuseService.setStatus(
      request: request,
      status: status,
      actionedBy: _actorId,
      actionReason: reason,
    );
  }

  // ── Early-leave requests ─────────────────────────────────────────────────────

  StreamSubscription<List<EarlyLeaveRequest>>? _earlySub;
  List<EarlyLeaveRequest> _earlyLeave = const [];
  bool _earlyLeaveLoading = true;

  List<EarlyLeaveRequest> get earlyLeave => _earlyLeave;
  bool get earlyLeaveLoading => _earlyLeaveLoading;
  int get pendingEarlyLeaveCount =>
      _earlyLeave.where((r) => r.status == EarlyLeaveStatus.pending).length;

  void _subscribeEarlyLeave() {
    _earlySub?.cancel();
    _earlySub = _earlyLeaveService.streamStoreRequests(storeId).listen(
      (requests) {
        _earlyLeave = requests;
        _earlyLeaveLoading = false;
        notifyListeners();
      },
      onError: (Object e) {
        debugPrint('Error streaming store early leave: $e');
        _earlyLeaveLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> actionEarlyLeave(
    EarlyLeaveRequest request,
    EarlyLeaveStatus status, {
    String? reason,
  }) async {
    await _earlyLeaveService.setStatus(
      request: request,
      status: status,
      actionedBy: _actorId,
      actionReason: reason,
    );
  }

  // ── Salary advances ─────────────────────────────────────────────────────────

  StreamSubscription<List<SalaryAdvance>>? _advanceSub;
  List<SalaryAdvance> _advances = const [];
  bool _advancesLoading = true;

  List<SalaryAdvance> get advances => _advances;
  bool get advancesLoading => _advancesLoading;
  int get pendingAdvanceCount =>
      _advances.where((a) => a.status == AdvanceStatus.pending).length;

  void _subscribeAdvances() {
    _advanceSub?.cancel();
    _advanceSub = _advanceService
        .streamStoreAdvances(storeId)
        .listen(
          (advances) {
            _advances = advances;
            _advancesLoading = false;
            notifyListeners();
          },
          onError: (Object e) {
            debugPrint('Error streaming store salary advances: $e');
            _advancesLoading = false;
            notifyListeners();
          },
        );
  }

  Future<void> actionAdvance(
    SalaryAdvance advance,
    AdvanceStatus status, {
    String? reason,
  }) async {
    await _advanceService.setAdvanceStatus(
      storeId: storeId,
      advanceId: advance.id,
      status: status,
      actionedBy: _actorId,
      actionReason: reason,
    );
  }

  /// Pending requests of every kind, for the Requests nav badge.
  int get pendingRequestCount =>
      pendingLeaveCount +
      pendingLateExcuseCount +
      pendingEarlyLeaveCount +
      pendingAdvanceCount;

  // ── Approver names ───────────────────────────────────────────────────────────

  bool _disposed = false;

  /// Readable name for a request's `actionedBy` (see [ActorNameService]).
  /// Returns null until a UID's name is resolved; listeners are notified then.
  String? actorName(String? actionedBy) {
    final id = actionedBy?.trim();
    if (id == null || id.isEmpty) return null;
    if (id == _uid) return managerName;
    final cached = _actorNames.cachedName(id);
    if (cached != null) return cached;
    _actorNames.resolve(id).then((_) {
      if (!_disposed) notifyListeners();
    });
    return null;
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  String get _actorId => _firebaseAuth.currentUser?.uid ?? 'unknown';

  DateTime _startOfToday() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _disposed = true;
    _userSub?.cancel();
    _attendanceSub?.cancel();
    _homeSub?.cancel();
    _midnightTimer?.cancel();
    _employeesSub?.cancel();
    _leaveSub?.cancel();
    _lateSub?.cancel();
    _earlySub?.cancel();
    _advanceSub?.cancel();
    _linkedEmployeeSub?.cancel();
    _selfAttendance?.dispose();
    _dailySales?.dispose();
    _dailyExpenses?.dispose();
    super.dispose();
  }
}
