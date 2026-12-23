// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get attendance => 'Attendance';

  @override
  String get payroll => 'Payroll';

  @override
  String get profile => 'Profile';

  @override
  String get appearance => 'Appearance';

  @override
  String get language => 'Language';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get employeeId => 'Employee ID';

  @override
  String get position => 'Position';

  @override
  String get department => 'Department';

  @override
  String get logout => 'Logout';

  @override
  String get recentAttendance => 'Recent Attendance';

  @override
  String get viewAllAttendance => 'View all attendance';

  @override
  String get checkIn => 'Check In';

  @override
  String get checkOut => 'Check Out';

  @override
  String get checkOutAvailableAfterMinShift =>
      'You can check out 1 minute after checking in.';

  @override
  String get checkedIn => 'Checked In';

  @override
  String get notCheckedIn => 'Not Checked In';

  @override
  String get checkedOut => 'Checked Out';

  @override
  String get onLeave => 'On Leave';

  @override
  String get present => 'Present';

  @override
  String get late => 'Late';

  @override
  String get absent => 'Absent';

  @override
  String get leave => 'Leave';

  @override
  String get dayOff => 'Day Off';

  @override
  String get onDayOffToday => 'You are scheduled off today.';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get requestLeave => 'Request Leave';

  @override
  String get myPayslips => 'My Payslips';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get noteRequired => 'Note (Required)';

  @override
  String get addNoteCheckInLate => 'Add a note if you are checking in late.';

  @override
  String get addNoteCheckOutEarly =>
      'Add a note if you are checking out early.';

  @override
  String get confirmLogoutTitle => 'Confirm Logout';

  @override
  String get confirmLogoutMessage => 'Are you sure you want to logout?';

  @override
  String get yesLogout => 'Yes, Logout';

  @override
  String get attendanceHistory => 'Attendance History';

  @override
  String get noteOptional => 'Note (Optional)';

  @override
  String get alreadyCheckedIn => 'You\'re already checked in today.';

  @override
  String checkInSuccess(String status) {
    return 'Checked in — $status';
  }

  @override
  String checkInWindowOpensAt(String time) {
    return 'Check-in opens at $time.';
  }

  @override
  String checkInWindowShiftEnded(String time) {
    return 'Your shift ended at $time. Ask your manager to record your attendance.';
  }

  @override
  String get locationRequiredRemote =>
      'Turn on location to check in or out remotely.';

  @override
  String get checkInFailed => 'Check-in failed. Please try again.';

  @override
  String get alreadyCheckedOut => 'You\'re already checked out today.';

  @override
  String get checkOutSuccess => 'Checked out successful';

  @override
  String get checkOutFailed => 'Check-out failed. Please try again.';

  @override
  String get checkInQueuedOffline =>
      'You\'re offline — check-in saved and will sync automatically.';

  @override
  String get checkOutQueuedOffline =>
      'You\'re offline — check-out saved and will sync automatically.';

  @override
  String get photoCaptureFailed =>
      'Couldn\'t take the photo. Please try again.';

  @override
  String get pendingSync => 'Pending sync';

  @override
  String get onLeaveToday => 'You are on leave today';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get save => 'Save';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get myLeaves => 'My Leaves';

  @override
  String get noLeavesRequestedYet => 'No leaves requested yet.';

  @override
  String requestedOnDate(String date) {
    return 'Requested on $date';
  }

  @override
  String get leaveRequestSubmittedSuccess =>
      'Leave request submitted successfully.';

  @override
  String get leaveType => 'Leave Type';

  @override
  String get dateRange => 'Date Range';

  @override
  String get startDate => 'Start Date';

  @override
  String get endDate => 'End Date';

  @override
  String get reason => 'Reason';

  @override
  String get enterLeaveReason => 'Enter reason for your leave...';

  @override
  String get pleaseEnterReason => 'Please enter a reason';

  @override
  String get attachmentOptional => 'Attachment (Optional)';

  @override
  String get tapToSelectDocument => 'Tap to select a document';

  @override
  String get submitRequest => 'Submit Request';

  @override
  String errorPrefix(String message) {
    return 'Error: $message';
  }

  @override
  String get sickLeave => 'Sick Leave';

  @override
  String get paidLeave => 'Paid Leave';

  @override
  String get otherLeave => 'Other';

  @override
  String get unpaidLeave => 'Unpaid Leave';

  @override
  String get annualLeave => 'Annual Leave';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusDeducted => 'Deducted';

  @override
  String get myAdvances => 'My Advances';

  @override
  String get requestAdvance => 'Request Advance';

  @override
  String get noAdvancesRequestedYet => 'No advances requested yet.';

  @override
  String get outstandingAdvanceBalance => 'Outstanding advance balance';

  @override
  String get advanceAmount => 'Advance Amount';

  @override
  String get enterAdvanceAmount => 'Enter amount';

  @override
  String get pleaseEnterValidAmount => 'Please enter a valid amount';

  @override
  String get enterAdvanceReason => 'Enter reason for your advance...';

  @override
  String get advanceDeductionNote =>
      'This advance will be deducted in full from your next payroll once approved.';

  @override
  String get advanceRequestSubmittedSuccess =>
      'Advance request submitted successfully.';

  @override
  String get attendanceReminders => 'Attendance Reminders';

  @override
  String get dailyCheckInOutAlerts => 'Daily Check-in/out Alerts';

  @override
  String get dailyCheckInOutAlertsSubtitle =>
      'Get reminded 15 mins before shift starts and after shift ends.';

  @override
  String get testNotificationSent =>
      'Test notification sent! Check your notification tray or allow permissions if prompted.';

  @override
  String get testNotificationNow => 'Test Notification Now';

  @override
  String get notifications => 'Notifications';

  @override
  String get leaveNotifications => 'Leave Notifications';

  @override
  String get leaveNotificationsSubtitle =>
      'Get notified when your leave request is approved or rejected.';

  @override
  String get scheduleTitle => 'Schedule';

  @override
  String get today => 'Today';

  @override
  String get holiday => 'Holiday';

  @override
  String get yourDaysOff => 'Your Days Off';

  @override
  String get holidaysThisMonth => 'Holidays';

  @override
  String get noDaysOffThisMonth => 'No days off scheduled this month.';

  @override
  String get noHolidaysThisMonth => 'No holidays this month.';

  @override
  String get deductions => 'Deductions';

  @override
  String get deductionsThisPeriod => 'Deductions This Period';

  @override
  String get total => 'Total';

  @override
  String get periodFirstHalf => '1st–15th';

  @override
  String get periodSecondHalf => '16th–end of month';

  @override
  String get periodFullMonth => 'This month';

  @override
  String get estimatedFromAttendance =>
      'Estimated from your attendance so far. Final amounts are set when payroll is run.';

  @override
  String get scanToCheckIn => 'Scan to Check In';

  @override
  String get scanToCheckOut => 'Scan to Check Out';

  @override
  String get scanQrTitle => 'Scan Store QR';

  @override
  String get scanQrInstruction =>
      'Point your camera at the store\'s check-in QR code.';

  @override
  String get qrWrongStore => 'This QR code belongs to a different store.';

  @override
  String get qrInvalidCode => 'That\'s not a valid check-in QR code.';

  @override
  String get cameraPermissionRequired =>
      'Camera access is needed to scan. Enable it in Settings.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get payslipHistory => 'Payslip History';

  @override
  String get latestPayslip => 'Latest Payslip';

  @override
  String get currentDeductions => 'Current Deductions';

  @override
  String get payslipPaid => 'Paid';

  @override
  String get payslipPending => 'Pending';

  @override
  String payrollRunNumber(String id) {
    return 'Run #$id';
  }

  @override
  String paidOnDate(String date) {
    return 'Paid on $date';
  }

  @override
  String get previewFinalizedNote => 'Preview · finalized when payroll runs';

  @override
  String get awaitingPayment => 'Awaiting payment';

  @override
  String get pendingPayment => 'Pending payment';

  @override
  String get earnings => 'Earnings';

  @override
  String get netPay => 'Net Pay';

  @override
  String get basicSalary => 'Basic salary';

  @override
  String get overtime => 'Overtime';

  @override
  String get holidayWorkPay => 'Public holiday work';

  @override
  String holidayDaysWorkedNote(int count) {
    return '$count day(s)';
  }

  @override
  String get bonuses => 'Bonuses';

  @override
  String get allowances => 'Allowances';

  @override
  String get tax => 'Tax';

  @override
  String get leaveDeductionLabel => 'Leave deduction';

  @override
  String get otherDeduction => 'Other';

  @override
  String get missedCheckOut => 'Missed check-out';

  @override
  String get payslipProvisionalNote =>
      'These figures are provisional and may change until payroll is finalized.';

  @override
  String get noPayslipsYet => 'No payslips yet';

  @override
  String get payslipsWillAppearHere =>
      'Your payslips will appear here once payroll runs.';

  @override
  String get lateExcusesTitle => 'Late Excuses';

  @override
  String get requestLateExcuse => 'Request Excuse';

  @override
  String get noLateExcusesYet => 'No late excuse requests yet.';

  @override
  String get selectLateDay => 'Select a late day';

  @override
  String get noExcusableLateDays =>
      'You have no late days to request an excuse for.';

  @override
  String get lateExcuseReasonHint => 'Why should this lateness be excused?';

  @override
  String get lateExcuseSubmittedSuccess => 'Late excuse request submitted.';

  @override
  String get lateExcuseDeductionNote =>
      'If approved, this day\'s lateness won\'t be deducted from your pay.';

  @override
  String minutesLate(int minutes) {
    return '$minutes min late';
  }

  @override
  String get lateExcusePastDay => 'Past late day';

  @override
  String get lateExcuseUpcomingDay => 'Upcoming day';

  @override
  String get selectUpcomingLateDay => 'Select the day you\'ll be late';

  @override
  String approvedBy(String name) {
    return 'Approved by $name';
  }

  @override
  String rejectedBy(String name) {
    return 'Rejected by $name';
  }

  @override
  String get manage => 'Manage';

  @override
  String get requests => 'Requests';

  @override
  String get advance => 'Advance';

  @override
  String get switchStore => 'Switch store';

  @override
  String get leaveRequests => 'Leave requests';

  @override
  String get leaveRequestsSubtitle => 'Review and approve time off';

  @override
  String get lateExcuses => 'Late excuses';

  @override
  String get lateExcusesSubtitle => 'Review late-arrival excuses';

  @override
  String get salaryAdvances => 'Salary advances';

  @override
  String get salaryAdvancesSubtitle => 'Review advance requests';

  @override
  String get attendanceSubtitle => 'See who\'s in today';

  @override
  String get noAttendanceForDay => 'No attendance records for this day.';

  @override
  String get noAttendanceRecorded => 'No attendance recorded';

  @override
  String get publicHoliday => 'Public holiday';

  @override
  String get scheduledDayOff => 'Scheduled day off';

  @override
  String durationHoursMinutes(String hours, String minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get lateExcused => 'Late excused';

  @override
  String get photoIn => 'In';

  @override
  String get photoOut => 'Out';

  @override
  String get inLocation => 'In location';

  @override
  String get outLocation => 'Out location';

  @override
  String get couldNotOpenMaps => 'Could not open maps.';

  @override
  String get noLeaveRequestsYet => 'No leave requests yet.';

  @override
  String get noAdvanceRequestsYet => 'No salary advance requests yet.';

  @override
  String requestedAs(String type) {
    return 'Requested as $type';
  }

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get decisionNoteHint => 'Reason shown to the employee';

  @override
  String couldNotUpdate(String error) {
    return 'Could not update: $error';
  }

  @override
  String get approveLeaveTitle => 'Approve leave?';

  @override
  String get rejectLeaveTitle => 'Reject leave?';

  @override
  String get leaveApproved => 'Leave approved.';

  @override
  String get leaveRejected => 'Leave rejected.';

  @override
  String advanceSubtitle(String amount) {
    return 'Advance · $amount';
  }

  @override
  String approveAdvanceTitle(String amount) {
    return 'Approve $amount advance?';
  }

  @override
  String rejectAdvanceTitle(String amount) {
    return 'Reject $amount advance?';
  }

  @override
  String get advanceApproved => 'Advance approved.';

  @override
  String get advanceRejected => 'Advance rejected.';

  @override
  String get lateExcuseLabel => 'Late excuse';

  @override
  String get approveLateExcuseTitle => 'Approve late excuse?';

  @override
  String get rejectLateExcuseTitle => 'Reject late excuse?';

  @override
  String get lateExcuseApproved => 'Late excuse approved.';

  @override
  String get lateExcuseRejected => 'Late excuse rejected.';

  @override
  String get displayName => 'Display name';

  @override
  String get profileUpdated => 'Profile updated.';

  @override
  String get profilePhotoUpdated => 'Profile photo updated.';

  @override
  String couldNotUploadPhoto(String error) {
    return 'Could not upload photo: $error';
  }

  @override
  String get store => 'Store';

  @override
  String get role => 'Role';

  @override
  String get employeeRequests => 'Employee requests';

  @override
  String get employeeRequestsSubtitle =>
      'Get notified when employees submit leave or late-excuse requests';

  @override
  String get selectStore => 'Select a store';

  @override
  String get retry => 'Retry';

  @override
  String get noStoreAskOwner =>
      'Your account is ready. Ask a store owner to add you to their store using this email:';

  @override
  String get noStoreCopyEmail => 'Copy email';

  @override
  String get noStoreEmailCopied => 'Email copied';

  @override
  String get noStoreCheckAgain => 'Check again';

  @override
  String get noStoreNotYet => 'You haven\'t been added to a store yet.';

  @override
  String get noStoreEmployeeHint =>
      'Are you an employee? Sign out and log in with your token.';

  @override
  String get noStoreRoleMessage =>
      'This account isn\'t a member of any store. Ask a store owner to add you, then sign in again.';

  @override
  String welcomeUser(String name) {
    return 'Welcome, $name';
  }

  @override
  String get couldNotLoadStores =>
      'Could not load your stores. Please try again.';

  @override
  String get nssfPension => 'NSSF pension';

  @override
  String get leaveSelectedDays => 'Selected days';

  @override
  String leaveDaysCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get leaveDaysLeft => 'Days left this year';

  @override
  String leaveDaysLeftOf(int remaining, int limit) {
    return '$remaining of $limit days';
  }

  @override
  String get leaveNoLimit => 'No limit';

  @override
  String leaveOverLimit(int days) {
    return '$days of these days are over your yearly limit and will be deducted from your salary.';
  }

  @override
  String get earlyLeaveTitle => 'Early Leave';

  @override
  String get earlyLeaveSubtitle => 'Review requests to leave early';

  @override
  String get earlyLeaveTab => 'Early';

  @override
  String get requestEarlyLeave => 'Request Early Leave';

  @override
  String get noEarlyLeaveYet => 'No early leave requests yet.';

  @override
  String get filterAll => 'All';

  @override
  String get noMatchingRequests => 'No requests match this filter.';

  @override
  String get earlyLeaveDay => 'Choose the day';

  @override
  String get earlyLeaveTime => 'Choose the time you\'ll leave';

  @override
  String leaveAtTime(String time) {
    return 'Leave at $time';
  }

  @override
  String get earlyLeaveReasonHint => 'Why do you need to leave early?';

  @override
  String get earlyLeaveSubmittedSuccess => 'Early leave request submitted.';

  @override
  String get earlyLeaveDeductionNote =>
      'If approved, leaving early that day won\'t be deducted from your pay.';

  @override
  String get earlyLeaveLabel => 'Early leave';

  @override
  String get approveEarlyLeaveTitle => 'Approve early leave?';

  @override
  String get rejectEarlyLeaveTitle => 'Reject early leave?';

  @override
  String get earlyLeaveApproved => 'Early leave approved.';

  @override
  String get earlyLeaveRejected => 'Early leave rejected.';

  @override
  String get chooseLeaveType => 'Choose a leave type';

  @override
  String get updateAvailableTitle => 'Update available';

  @override
  String updateAvailableMessage(String version) {
    return 'Version $version of Kottra is available. Update to get the latest fixes and features.';
  }

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String updateRequiredMessage(String version) {
    return 'This version of Kottra is no longer supported. Please update to version $version to keep using the app.';
  }

  @override
  String get updateWhatsNew => 'What\'s new';

  @override
  String updateCurrentVersion(String version) {
    return 'Installed version: $version';
  }

  @override
  String get updateLater => 'Later';

  @override
  String get updateNow => 'Update';

  @override
  String get onShift => 'On Shift';

  @override
  String staffCheckedInSummary(int checkedIn, int total) {
    return '$checkedIn of $total staff checked in';
  }

  @override
  String get loginWelcome => 'Welcome back';

  @override
  String get loginEmail => 'Email';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginToken => 'Token';

  @override
  String get loginTokenHint => 'Employee login token';

  @override
  String get loginTokenHelp =>
      'Ask your manager for a token. Each token works once.';

  @override
  String get loginPaste => 'Paste';

  @override
  String get loginScanQr => 'Scan QR code';

  @override
  String get scanUploadQr => 'Upload QR image';

  @override
  String get scanUploadInvalid =>
      'No login QR code found in that image. Choose another one, or ask your manager.';

  @override
  String get loginScanInstruction =>
      'Point your camera at the login QR code from your manager.';

  @override
  String get loginScanInvalid =>
      'That\'s not a login QR code. Ask your manager for one.';

  @override
  String get loginButton => 'Log in';

  @override
  String get loginErrorMissingCredentials => 'Enter your email and password.';

  @override
  String get loginErrorMissingToken => 'Enter your login token.';

  @override
  String get loginErrorInvalidEmail =>
      'That email address isn\'t valid. Check it and try again.';

  @override
  String get loginErrorWrongCredentials =>
      'Wrong email or password. Try again.';

  @override
  String get loginErrorDeactivated =>
      'Your account is no longer active. Contact your manager.';

  @override
  String get loginErrorTooManyAttempts =>
      'Too many attempts. Wait a few minutes, then try again.';

  @override
  String get loginErrorNetwork =>
      'Couldn\'t connect. Check your internet and try again.';

  @override
  String get loginErrorTokenInvalid =>
      'That token isn\'t valid. Copy it again, or ask your manager for a new one.';

  @override
  String get loginErrorTokenUsed =>
      'That token was already used. Ask your manager for a new one.';

  @override
  String get loginErrorTokenExpired =>
      'That token has expired. Ask your manager for a new one.';

  @override
  String get loginErrorUnknown => 'Couldn\'t log in. Try again.';

  @override
  String get loginOr => 'or';

  @override
  String get loginGoogle => 'Continue with Google';

  @override
  String get loginApple => 'Continue with Apple';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get loginInProgress => 'Please wait';

  @override
  String get loginErrorMissingEmail =>
      'Enter your email first to get a password reset link.';

  @override
  String loginResetSent(String email) {
    return 'If $email has an account, a link to set a new password is on its way. Check your spam folder too.';
  }

  @override
  String get dailySales => 'Daily sales';

  @override
  String get dailySalesRefresh => 'Refresh sales';

  @override
  String get dailySalesError => 'Couldn\'t load sales. Try again.';

  @override
  String get netSales => 'Net sales';

  @override
  String get grossSales => 'Gross sales';

  @override
  String get salesDiscount => 'Discount';

  @override
  String get salesPaid => 'Paid';

  @override
  String get salesUnpaid => 'Unpaid';

  @override
  String get salesBills => 'Bills';

  @override
  String previousDayAmount(String amount) {
    return 'Previous day: $amount';
  }

  @override
  String get dailyExpenses => 'Daily expenses';

  @override
  String get dailyExpensesRefresh => 'Refresh expenses';

  @override
  String get dailyExpensesError => 'Couldn\'t load expenses. Try again.';

  @override
  String get totalExpenses => 'Total expenses';

  @override
  String get expensesTheRest => 'Everything else';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountInfo =>
      'This deletes your login, profile and photo, and removes you from every store. It can\'t be undone.';

  @override
  String get deleteAccountEmployeeInfo =>
      'Your store manages this account, so we\'ll ask them to delete it. You can keep using the app until they do.';

  @override
  String get deleteAccountKept =>
      'The store keeps its own records, such as sales, attendance and payroll.';

  @override
  String get deleteAccountPassword => 'Enter your password to confirm';

  @override
  String get deleteAccountAppleHint =>
      'You\'ll sign in with Apple again to confirm it\'s you.';

  @override
  String get deleteAccountGoogleHint =>
      'You\'ll sign in with Google again to confirm it\'s you.';

  @override
  String get deleteAccountConfirm => 'Delete your account?';

  @override
  String get deleteAccountConfirmMessage => 'This can\'t be undone.';

  @override
  String get deleteAccountRequestConfirm =>
      'Ask your store to delete your account?';

  @override
  String get deleteAccountSendRequest => 'Send request';

  @override
  String get deleteAccountRequested =>
      'Request sent. Your account will be deleted once your store approves it.';

  @override
  String get deleteAccountDone => 'Your account was deleted.';

  @override
  String get deleteAccountErrorNoPassword => 'Enter your password.';

  @override
  String get deleteAccountErrorWrongPassword =>
      'That password isn\'t right. Try again.';

  @override
  String get deleteAccountErrorWrongAccount =>
      'That\'s a different account. Choose the one you logged in with.';

  @override
  String deleteAccountErrorOwnsStore(String stores) {
    return 'You\'re the only owner of: $stores. Add another owner or delete the store in Kottra POS first.';
  }

  @override
  String get deleteAccountErrorUnknown =>
      'Couldn\'t delete your account. Try again.';
}
