// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class AppLocalizationsKm extends AppLocalizations {
  AppLocalizationsKm([String locale = 'km']) : super(locale);

  @override
  String get home => 'ទំព័រដើម';

  @override
  String get attendance => 'វត្តមាន';

  @override
  String get payroll => 'ប្រាក់ខែ';

  @override
  String get profile => 'គណនី';

  @override
  String get appearance => 'រូបរាង';

  @override
  String get language => 'ភាសា';

  @override
  String get themeAuto => 'ស្វ័យប្រវត្តិ';

  @override
  String get themeLight => 'ភ្លឺ';

  @override
  String get themeDark => 'ងងឹត';

  @override
  String get employeeId => 'លេខសម្គាល់បុគ្គលិក';

  @override
  String get position => 'តួនាទី';

  @override
  String get department => 'ផ្នែក';

  @override
  String get logout => 'ចាកចេញ';

  @override
  String get recentAttendance => 'វត្តមានថ្មីៗ';

  @override
  String get viewAllAttendance => 'មើលវត្តមានទាំងអស់';

  @override
  String get checkIn => 'កត់វត្តមានចូល';

  @override
  String get checkOut => 'កត់វត្តមានចេញ';

  @override
  String get checkOutAvailableAfterMinShift =>
      'អ្នកអាចកត់វត្តមានចេញបាន ១ នាទីបន្ទាប់ពីកត់វត្តមានចូល។';

  @override
  String get checkedIn => 'បានកត់វត្តមានចូល';

  @override
  String get notCheckedIn => 'មិនទាន់កត់វត្តមានចូល';

  @override
  String get checkedOut => 'បានកត់វត្តមានចេញ';

  @override
  String get onLeave => 'ឈប់សម្រាក';

  @override
  String get present => 'មកធ្វើការ';

  @override
  String get late => 'យឺត';

  @override
  String get absent => 'អវត្តមាន';

  @override
  String get leave => 'ឈប់សម្រាក';

  @override
  String get dayOff => 'ថ្ងៃឈប់';

  @override
  String get onDayOffToday => 'ថ្ងៃនេះជាថ្ងៃឈប់សម្រាករបស់អ្នក។';

  @override
  String get quickActions => 'សកម្មភាពរហ័ស';

  @override
  String get requestLeave => 'ស្នើសុំ​ឈប់សម្រាក';

  @override
  String get myPayslips => 'របាយការណ៍ប្រាក់ខែ';

  @override
  String get cancel => 'បោះបង់';

  @override
  String get confirm => 'បញ្ជាក់';

  @override
  String get noteRequired => 'ចំណាំ (ទាមទារ)';

  @override
  String get addNoteCheckInLate => 'បន្ថែមចំណាំប្រសិនបើអ្នកកត់វត្តមានចូលយឺត។';

  @override
  String get addNoteCheckOutEarly => 'បន្ថែមចំណាំប្រសិនបើអ្នកកត់វត្តមានចេញមុន។';

  @override
  String get confirmLogoutTitle => 'បញ្ជាក់ការចាកចេញ';

  @override
  String get confirmLogoutMessage => 'តើអ្នកពិតជាចង់ចាកចេញមែនទេ?';

  @override
  String get yesLogout => 'បាទ/ចាស, ចាកចេញ';

  @override
  String get attendanceHistory => 'ប្រវត្តិវត្តមាន';

  @override
  String get noteOptional => 'ចំណាំ (ជាជម្រើស)';

  @override
  String get alreadyCheckedIn => 'អ្នកបានកត់វត្តមានចូលរួចហើយសម្រាប់ថ្ងៃនេះ។';

  @override
  String checkInSuccess(String status) {
    return 'បានកត់វត្តមានចូល — $status';
  }

  @override
  String checkInWindowOpensAt(String time) {
    return 'អាចកត់វត្តមានចូលបានចាប់ពីម៉ោង $time។';
  }

  @override
  String checkInWindowShiftEnded(String time) {
    return 'វេនការងាររបស់អ្នកបានបញ្ចប់នៅម៉ោង $time។ សូមស្នើអ្នកគ្រប់គ្រងកត់ត្រាវត្តមានរបស់អ្នក។';
  }

  @override
  String get locationRequiredRemote => 'សូមបើកទីតាំង ដើម្បីកត់វត្តមានពីចម្ងាយ។';

  @override
  String get checkInFailed => 'ការកត់វត្តមានចូលបានបរាជ័យ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get alreadyCheckedOut => 'អ្នកបានកត់វត្តមានចេញរួចហើយសម្រាប់ថ្ងៃនេះ។';

  @override
  String get checkOutSuccess => 'បានកត់វត្តមានចេញដោយជោគជ័យ';

  @override
  String get checkOutFailed => 'ការកត់វត្តមានចេញបានបរាជ័យ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get checkInQueuedOffline =>
      'អ្នកគ្មានអ៊ីនធឺណិត — ការកត់វត្តមានចូលត្រូវបានរក្សាទុក ហើយនឹងធ្វើសមកាលកម្មដោយស្វ័យប្រវត្តិ។';

  @override
  String get checkOutQueuedOffline =>
      'អ្នកគ្មានអ៊ីនធឺណិត — ការកត់វត្តមានចេញត្រូវបានរក្សាទុក ហើយនឹងធ្វើសមកាលកម្មដោយស្វ័យប្រវត្តិ។';

  @override
  String get photoCaptureFailed => 'មិនអាចថតរូបបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get pendingSync => 'កំពុងរង់ចាំសមកាលកម្ម';

  @override
  String get onLeaveToday => 'អ្នកឈប់សម្រាកនៅថ្ងៃនេះ';

  @override
  String get editProfile => 'កែប្រែគណនី';

  @override
  String get firstName => 'នាមខ្លួន';

  @override
  String get lastName => 'នាមត្រកូល';

  @override
  String get save => 'រក្សាទុក';

  @override
  String get goodMorning => 'អរុណសួស្តី';

  @override
  String get goodAfternoon => 'ទិវាសួស្តី';

  @override
  String get goodEvening => 'សាយ័ន្តសួស្តី';

  @override
  String get myLeaves => 'ការសុំច្បាប់របស់ខ្ញុំ';

  @override
  String get noLeavesRequestedYet => 'មិនទាន់មានការស្នើសុំឈប់សម្រាកនៅឡើយទេ។';

  @override
  String requestedOnDate(String date) {
    return 'បានស្នើសុំនៅ $date';
  }

  @override
  String get leaveRequestSubmittedSuccess =>
      'ការស្នើសុំឈប់សម្រាកត្រូវបានបញ្ជូនដោយជោគជ័យ។';

  @override
  String get leaveType => 'ប្រភេទនៃការឈប់សម្រាក';

  @override
  String get dateRange => 'រយៈពេល';

  @override
  String get startDate => 'ថ្ងៃចាប់ផ្តើម';

  @override
  String get endDate => 'ថ្ងៃបញ្ចប់';

  @override
  String get reason => 'មូលហេតុ';

  @override
  String get enterLeaveReason => 'បញ្ចូលមូលហេតុនៃការឈប់សម្រាករបស់អ្នក...';

  @override
  String get pleaseEnterReason => 'សូមបញ្ចូលមូលហេតុ';

  @override
  String get attachmentOptional => 'ឯកសារភ្ជាប់ (ជាជម្រើស)';

  @override
  String get tapToSelectDocument => 'ប៉ះដើម្បីជ្រើសរើសឯកសារ';

  @override
  String get submitRequest => 'បញ្ជូនការស្នើសុំ';

  @override
  String errorPrefix(String message) {
    return 'កំហុស: $message';
  }

  @override
  String get sickLeave => 'ច្បាប់ឈឺ';

  @override
  String get paidLeave => 'ច្បាប់សម្រាកមានប្រាក់ឈ្នួល';

  @override
  String get otherLeave => 'ផ្សេងៗ';

  @override
  String get unpaidLeave => 'ច្បាប់សម្រាកគ្មានប្រាក់ឈ្នួល';

  @override
  String get annualLeave => 'ច្បាប់សម្រាកប្រចាំឆ្នាំ';

  @override
  String get statusPending => 'រង់ចាំការអនុម័ត';

  @override
  String get statusApproved => 'បានអនុម័ត';

  @override
  String get statusRejected => 'បានបដិសេធ';

  @override
  String get statusDeducted => 'បានកាត់';

  @override
  String get myAdvances => 'បុរេប្រទានរបស់ខ្ញុំ';

  @override
  String get requestAdvance => 'ស្នើសុំ​បុរេ⁠ប្រទាន';

  @override
  String get noAdvancesRequestedYet => 'មិនទាន់មានការស្នើសុំបុរេប្រទានទេ។';

  @override
  String get outstandingAdvanceBalance => 'សមតុល្យបុរេប្រទាននៅសល់';

  @override
  String get advanceAmount => 'ចំនួនបុរេប្រទាន';

  @override
  String get enterAdvanceAmount => 'បញ្ចូលចំនួនទឹកប្រាក់';

  @override
  String get pleaseEnterValidAmount => 'សូមបញ្ចូលចំនួនទឹកប្រាក់ត្រឹមត្រូវ';

  @override
  String get enterAdvanceReason => 'បញ្ចូលមូលហេតុនៃការស្នើសុំបុរេប្រទាន...';

  @override
  String get advanceDeductionNote =>
      'បុរេប្រទាននេះនឹងត្រូវកាត់ទាំងស្រុងពីប្រាក់ខែបន្ទាប់របស់អ្នក បន្ទាប់ពីត្រូវបានអនុម័ត។';

  @override
  String get advanceRequestSubmittedSuccess =>
      'ការស្នើសុំបុរេប្រទានត្រូវបានដាក់ស្នើដោយជោគជ័យ។';

  @override
  String get attendanceReminders => 'ការរំលឹកវត្តមាន';

  @override
  String get dailyCheckInOutAlerts => 'ការជូនដំណឹងកត់វត្តមានចូល/ចេញប្រចាំថ្ងៃ';

  @override
  String get dailyCheckInOutAlertsSubtitle =>
      'ទទួលបានការរំលឹក ១៥ នាទីមុនពេលចាប់ផ្តើមវេន និងបន្ទាប់ពីវេនបញ្ចប់។';

  @override
  String get testNotificationSent =>
      'ការជូនដំណឹងសាកល្បងបានផ្ញើ! ពិនិត្យមើលការជូនដំណឹងរបស់អ្នក ឬអនុញ្ញាតការអនុញ្ញាតប្រសិនបើត្រូវបានសុំ។';

  @override
  String get testNotificationNow => 'សាកល្បងការជូនដំណឹងឥឡូវ';

  @override
  String get notifications => 'ការជូនដំណឹង';

  @override
  String get leaveNotifications => 'ការជូនដំណឹងច្បាប់ឈប់សម្រាក';

  @override
  String get leaveNotificationsSubtitle =>
      'ទទួលបានការជូនដំណឹងនៅពេលការស្នើសុំឈប់សម្រាករបស់អ្នកត្រូវបានអនុម័ត ឬបដិសេធ។';

  @override
  String get scheduleTitle => 'កាលវិភាគ';

  @override
  String get today => 'ថ្ងៃនេះ';

  @override
  String get holiday => 'ថ្ងៃឈប់បុណ្យ';

  @override
  String get yourDaysOff => 'ថ្ងៃឈប់សម្រាករបស់អ្នក';

  @override
  String get holidaysThisMonth => 'ថ្ងៃឈប់បុណ្យ';

  @override
  String get noDaysOffThisMonth => 'មិនមានថ្ងៃឈប់សម្រាកសម្រាប់ខែនេះទេ។';

  @override
  String get noHolidaysThisMonth => 'មិនមានថ្ងៃឈប់បុណ្យសម្រាប់ខែនេះទេ។';

  @override
  String get deductions => 'ការកាត់ប្រាក់';

  @override
  String get deductionsThisPeriod => 'ការកាត់ប្រាក់ក្នុងអំឡុងពេលនេះ';

  @override
  String get total => 'សរុប';

  @override
  String get periodFirstHalf => 'ថ្ងៃ១–១៥';

  @override
  String get periodSecondHalf => 'ថ្ងៃ១៦–ចុងខែ';

  @override
  String get periodFullMonth => 'ខែនេះ';

  @override
  String get estimatedFromAttendance =>
      'បា៉ន់ស្មានតាមវត្តមានរបស់អ្នករហូតមកដល់ពេលនេះ។ ចំនួនចុងក្រោយត្រូវបានកំណត់នៅពេលដំណើរការប្រាក់ខែ។';

  @override
  String get scanToCheckIn => 'ស្កេនដើម្បីចូល';

  @override
  String get scanToCheckOut => 'ស្កេនដើម្បីចេញ';

  @override
  String get scanQrTitle => 'ស្កេន QR ហាង';

  @override
  String get scanQrInstruction =>
      'តម្រង់កាមេរ៉ារបស់អ្នកទៅកាន់កូដ QR សម្រាប់ចុះវត្តមានរបស់ហាង។';

  @override
  String get qrWrongStore => 'កូដ QR នេះជាកម្មសិទ្ធិរបស់ហាងផ្សេង។';

  @override
  String get qrInvalidCode =>
      'នេះមិនមែនជាកូដ QR សម្រាប់ចុះវត្តមានត្រឹមត្រូវទេ។';

  @override
  String get cameraPermissionRequired =>
      'ត្រូវការការអនុញ្ញាតកាមេរ៉ាដើម្បីស្កេន។ សូមបើកវានៅក្នុងការកំណត់។';

  @override
  String get openSettings => 'បើកការកំណត់';

  @override
  String get payslipHistory => 'ប្រវត្តិប័ណ្ណប្រាក់ខែ';

  @override
  String get latestPayslip => 'ប័ណ្ណប្រាក់ខែចុងក្រោយ';

  @override
  String get currentDeductions => 'ការកាត់ប្រាក់បច្ចុប្បន្ន';

  @override
  String get payslipPaid => 'បានបង់ប្រាក់';

  @override
  String get payslipPending => 'រង់ចាំបង់ប្រាក់';

  @override
  String payrollRunNumber(String id) {
    return 'លេខ #$id';
  }

  @override
  String paidOnDate(String date) {
    return 'បង់ប្រាក់នៅ $date';
  }

  @override
  String get previewFinalizedNote => 'មើលជាមុន · បញ្ចប់នៅពេលដំណើរការប្រាក់ខែ';

  @override
  String get awaitingPayment => 'កំពុងរង់ចាំការបង់ប្រាក់';

  @override
  String get pendingPayment => 'រង់ចាំការបង់ប្រាក់';

  @override
  String get earnings => 'ប្រាក់ចំណូល';

  @override
  String get netPay => 'ប្រាក់សុទ្ធ';

  @override
  String get basicSalary => 'ប្រាក់ខែមូលដ្ឋាន';

  @override
  String get overtime => 'ម៉ោងបន្ថែម';

  @override
  String get holidayWorkPay => 'ធ្វើការថ្ងៃបុណ្យ';

  @override
  String holidayDaysWorkedNote(int count) {
    return '$count ថ្ងៃ';
  }

  @override
  String get bonuses => 'ប្រាក់រង្វាន់';

  @override
  String get allowances => 'ប្រាក់ឧបត្ថម្ភ';

  @override
  String get tax => 'ពន្ធ';

  @override
  String get leaveDeductionLabel => 'កាត់ប្រាក់ច្បាប់ឈប់សម្រាក';

  @override
  String get otherDeduction => 'ផ្សេងៗ';

  @override
  String get missedCheckOut => 'ភ្លេចចេញ';

  @override
  String get payslipProvisionalNote =>
      'តួលេខទាំងនេះជាបណ្តោះអាសន្ន ហើយអាចផ្លាស់ប្តូរ រហូតដល់ការគណនាប្រាក់ខែត្រូវបានបញ្ចប់។';

  @override
  String get noPayslipsYet => 'មិនទាន់មានប័ណ្ណប្រាក់ខែ';

  @override
  String get payslipsWillAppearHere =>
      'ប័ណ្ណប្រាក់ខែរបស់អ្នកនឹងបង្ហាញនៅទីនេះ បន្ទាប់ពីដំណើរការប្រាក់ខែ។';

  @override
  String get lateExcusesTitle => 'សុំលើកលែងការមកយឺត';

  @override
  String get requestLateExcuse => 'ស្នើសុំលើកលែង';

  @override
  String get noLateExcusesYet => 'មិនទាន់មានការស្នើសុំលើកលែងការមកយឺតទេ។';

  @override
  String get selectLateDay => 'ជ្រើសរើសថ្ងៃមកយឺត';

  @override
  String get noExcusableLateDays =>
      'អ្នកមិនមានថ្ងៃមកយឺតសម្រាប់ស្នើសុំលើកលែងទេ។';

  @override
  String get lateExcuseReasonHint => 'ហេតុអ្វីបានជាគួរលើកលែងការមកយឺតនេះ?';

  @override
  String get lateExcuseSubmittedSuccess => 'បានបញ្ជូនការស្នើសុំលើកលែងការមកយឺត។';

  @override
  String get lateExcuseDeductionNote =>
      'ប្រសិនបើត្រូវបានអនុម័ត ការមកយឺតនៃថ្ងៃនេះនឹងមិនត្រូវកាត់ប្រាក់ទេ។';

  @override
  String minutesLate(int minutes) {
    return 'យឺត $minutes នាទី';
  }

  @override
  String get lateExcusePastDay => 'ថ្ងៃដែលបានមកយឺត';

  @override
  String get lateExcuseUpcomingDay => 'ថ្ងៃខាងមុខ';

  @override
  String get selectUpcomingLateDay => 'ជ្រើសរើសថ្ងៃដែលអ្នកនឹងមកយឺត';

  @override
  String approvedBy(String name) {
    return 'អនុម័តដោយ $name';
  }

  @override
  String rejectedBy(String name) {
    return 'បដិសេធដោយ $name';
  }

  @override
  String get manage => 'គ្រប់គ្រង';

  @override
  String get requests => 'សំណើ';

  @override
  String get advance => 'បុរេប្រទាន';

  @override
  String get switchStore => 'ប្តូរហាង';

  @override
  String get leaveRequests => 'សំណើសុំច្បាប់';

  @override
  String get leaveRequestsSubtitle => 'ពិនិត្យ និងអនុម័តការឈប់សម្រាក';

  @override
  String get lateExcuses => 'ការសុំលើកលែងការមកយឺត';

  @override
  String get lateExcusesSubtitle => 'ពិនិត្យការសុំលើកលែងការមកយឺត';

  @override
  String get salaryAdvances => 'បុរេប្រទានប្រាក់ខែ';

  @override
  String get salaryAdvancesSubtitle => 'ពិនិត្យសំណើបុរេប្រទាន';

  @override
  String get attendanceSubtitle => 'មើលអ្នកដែលមកធ្វើការថ្ងៃនេះ';

  @override
  String get noAttendanceForDay => 'មិនមានកំណត់ត្រាវត្តមានសម្រាប់ថ្ងៃនេះទេ។';

  @override
  String get noAttendanceRecorded => 'មិនមានកំណត់ត្រាវត្តមាន';

  @override
  String get publicHoliday => 'ថ្ងៃឈប់សម្រាកសាធារណៈ';

  @override
  String get scheduledDayOff => 'ថ្ងៃឈប់តាមកាលវិភាគ';

  @override
  String durationHoursMinutes(String hours, String minutes) {
    return '$hours ម៉ោង $minutes នាទី';
  }

  @override
  String get lateExcused => 'បានលើកលែងការមកយឺត';

  @override
  String get photoIn => 'ចូល';

  @override
  String get photoOut => 'ចេញ';

  @override
  String get inLocation => 'ទីតាំងចូល';

  @override
  String get outLocation => 'ទីតាំងចេញ';

  @override
  String get couldNotOpenMaps => 'មិនអាចបើកផែនទីបានទេ។';

  @override
  String get noLeaveRequestsYet => 'មិនទាន់មានសំណើសុំច្បាប់នៅឡើយទេ។';

  @override
  String get noAdvanceRequestsYet => 'មិនទាន់មានសំណើបុរេប្រទាននៅឡើយទេ។';

  @override
  String requestedAs(String type) {
    return 'បានស្នើសុំជា $type';
  }

  @override
  String get approve => 'អនុម័ត';

  @override
  String get reject => 'បដិសេធ';

  @override
  String get decisionNoteHint => 'មូលហេតុដែលបង្ហាញដល់បុគ្គលិក';

  @override
  String couldNotUpdate(String error) {
    return 'មិនអាចធ្វើបច្ចុប្បន្នភាពបានទេ: $error';
  }

  @override
  String get approveLeaveTitle => 'អនុម័តការសុំច្បាប់?';

  @override
  String get rejectLeaveTitle => 'បដិសេធការសុំច្បាប់?';

  @override
  String get leaveApproved => 'បានអនុម័តការសុំច្បាប់។';

  @override
  String get leaveRejected => 'បានបដិសេធការសុំច្បាប់។';

  @override
  String advanceSubtitle(String amount) {
    return 'បុរេប្រទាន · $amount';
  }

  @override
  String approveAdvanceTitle(String amount) {
    return 'អនុម័តបុរេប្រទាន $amount?';
  }

  @override
  String rejectAdvanceTitle(String amount) {
    return 'បដិសេធបុរេប្រទាន $amount?';
  }

  @override
  String get advanceApproved => 'បានអនុម័តបុរេប្រទាន។';

  @override
  String get advanceRejected => 'បានបដិសេធបុរេប្រទាន។';

  @override
  String get lateExcuseLabel => 'សុំលើកលែងការមកយឺត';

  @override
  String get approveLateExcuseTitle => 'អនុម័តការសុំលើកលែងការមកយឺត?';

  @override
  String get rejectLateExcuseTitle => 'បដិសេធការសុំលើកលែងការមកយឺត?';

  @override
  String get lateExcuseApproved => 'បានអនុម័តការសុំលើកលែងការមកយឺត។';

  @override
  String get lateExcuseRejected => 'បានបដិសេធការសុំលើកលែងការមកយឺត។';

  @override
  String get displayName => 'ឈ្មោះបង្ហាញ';

  @override
  String get profileUpdated => 'បានកែប្រែគណនី។';

  @override
  String get profilePhotoUpdated => 'បានកែប្រែរូបថតគណនី។';

  @override
  String couldNotUploadPhoto(String error) {
    return 'មិនអាចផ្ទុករូបថតឡើងបានទេ: $error';
  }

  @override
  String get store => 'ហាង';

  @override
  String get role => 'តួនាទី';

  @override
  String get employeeRequests => 'សំណើរបស់បុគ្គលិក';

  @override
  String get employeeRequestsSubtitle =>
      'ទទួលការជូនដំណឹងនៅពេលបុគ្គលិកដាក់សំណើសុំច្បាប់ ឬសុំលើកលែងការមកយឺត';

  @override
  String get selectStore => 'ជ្រើសរើសហាង';

  @override
  String get retry => 'ព្យាយាមម្តងទៀត';

  @override
  String get noStoreAskOwner =>
      'គណនីរបស់អ្នករួចរាល់ហើយ។ សូមឱ្យម្ចាស់ហាងបន្ថែមអ្នកទៅក្នុងហាង ដោយប្រើអ៊ីមែលនេះ៖';

  @override
  String get noStoreCopyEmail => 'ចម្លងអ៊ីមែល';

  @override
  String get noStoreEmailCopied => 'បានចម្លងអ៊ីមែល';

  @override
  String get noStoreCheckAgain => 'ពិនិត្យម្តងទៀត';

  @override
  String get noStoreNotYet =>
      'អ្នកមិនទាន់ត្រូវបានបន្ថែមទៅក្នុងហាងណាមួយនៅឡើយទេ។';

  @override
  String get noStoreEmployeeHint =>
      'ជាបុគ្គលិកមែនទេ? សូមចាកចេញ រួចចូលប្រើដោយ Token។';

  @override
  String get noStoreRoleMessage =>
      'គណនីនេះមិនមែនជាសមាជិកនៃហាងណាមួយទេ។ សូមស្នើម្ចាស់ហាងឱ្យបន្ថែមអ្នក រួចចូលម្តងទៀត។';

  @override
  String welcomeUser(String name) {
    return 'សូមស្វាគមន៍, $name';
  }

  @override
  String get couldNotLoadStores =>
      'មិនអាចផ្ទុកហាងរបស់អ្នកបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get nssfPension => 'ប.ស.ស សោធន';

  @override
  String get leaveSelectedDays => 'ចំនួនថ្ងៃដែលបានជ្រើស';

  @override
  String leaveDaysCount(int days) {
    return '$days ថ្ងៃ';
  }

  @override
  String get leaveDaysLeft => 'ថ្ងៃឈប់ដែលនៅសល់ក្នុងឆ្នាំនេះ';

  @override
  String leaveDaysLeftOf(int remaining, int limit) {
    return '$remaining ក្នុងចំណោម $limit ថ្ងៃ';
  }

  @override
  String get leaveNoLimit => 'គ្មានកំណត់';

  @override
  String leaveOverLimit(int days) {
    return '$days ថ្ងៃ ក្នុងសំណើនេះ លើសកំណត់ប្រចាំឆ្នាំ ហើយនឹងត្រូវកាត់ពីប្រាក់ខែ។';
  }

  @override
  String get earlyLeaveTitle => 'សុំចេញ​មុន⁠ម៉ោង';

  @override
  String get earlyLeaveSubtitle => 'ពិនិត្យសំណើសុំចេញមុនម៉ោង';

  @override
  String get earlyLeaveTab => 'ចេញមុន';

  @override
  String get requestEarlyLeave => 'ស្នើសុំចេញមុនម៉ោង';

  @override
  String get noEarlyLeaveYet => 'មិនទាន់មានសំណើសុំចេញមុនម៉ោងទេ។';

  @override
  String get filterAll => 'ទាំងអស់';

  @override
  String get noMatchingRequests => 'មិនមានសំណើត្រូវនឹងតម្រងនេះទេ។';

  @override
  String get earlyLeaveDay => 'ជ្រើសរើសថ្ងៃ';

  @override
  String get earlyLeaveTime => 'ជ្រើសរើសម៉ោងដែលអ្នកនឹងចេញ';

  @override
  String leaveAtTime(String time) {
    return 'ចេញម៉ោង $time';
  }

  @override
  String get earlyLeaveReasonHint => 'ហេតុអ្វីបានជាអ្នកត្រូវចេញមុនម៉ោង?';

  @override
  String get earlyLeaveSubmittedSuccess => 'បានបញ្ជូនសំណើសុំចេញមុនម៉ោង។';

  @override
  String get earlyLeaveDeductionNote =>
      'ប្រសិនបើត្រូវបានអនុម័ត ការចេញមុនម៉ោងនៅថ្ងៃនោះនឹងមិនត្រូវកាត់ប្រាក់ទេ។';

  @override
  String get earlyLeaveLabel => 'សុំចេញមុនម៉ោង';

  @override
  String get approveEarlyLeaveTitle => 'អនុម័តសំណើសុំចេញមុនម៉ោង?';

  @override
  String get rejectEarlyLeaveTitle => 'បដិសេធសំណើសុំចេញមុនម៉ោង?';

  @override
  String get earlyLeaveApproved => 'បានអនុម័តសំណើសុំចេញមុនម៉ោង។';

  @override
  String get earlyLeaveRejected => 'បានបដិសេធសំណើសុំចេញមុនម៉ោង។';

  @override
  String get chooseLeaveType => 'សូមជ្រើសរើសប្រភេទច្បាប់';

  @override
  String get updateAvailableTitle => 'មានកំណែថ្មី';

  @override
  String updateAvailableMessage(String version) {
    return 'Kottra កំណែ $version អាចប្រើបានហើយ។ សូមធ្វើបច្ចុប្បន្នភាព ដើម្បីទទួលបានការកែលម្អ និងមុខងារថ្មីៗ។';
  }

  @override
  String get updateRequiredTitle => 'ត្រូវធ្វើបច្ចុប្បន្នភាព';

  @override
  String updateRequiredMessage(String version) {
    return 'កំណែ Kottra នេះលែងគាំទ្រហើយ។ សូមធ្វើបច្ចុប្បន្នភាពទៅកំណែ $version ដើម្បីបន្តប្រើកម្មវិធី។';
  }

  @override
  String get updateWhatsNew => 'អ្វីដែលថ្មី';

  @override
  String updateCurrentVersion(String version) {
    return 'កំណែបច្ចុប្បន្ន៖ $version';
  }

  @override
  String get updateLater => 'ពេលក្រោយ';

  @override
  String get updateNow => 'ធ្វើបច្ចុប្បន្នភាព';

  @override
  String get onShift => 'កំពុងធ្វើការ';

  @override
  String staffCheckedInSummary(int checkedIn, int total) {
    return 'បុគ្គលិក $checkedIn នាក់ ក្នុងចំណោម $total នាក់ បានកត់វត្តមានចូល';
  }

  @override
  String get loginWelcome => 'សូមស្វាគមន៍';

  @override
  String get loginEmail => 'អ៊ីមែល';

  @override
  String get loginPassword => 'ពាក្យសម្ងាត់';

  @override
  String get loginToken => 'Token';

  @override
  String get loginTokenHint => 'Token ចូលប្រើរបស់បុគ្គលិក';

  @override
  String get loginTokenHelp =>
      'សុំ Token ពីអ្នកគ្រប់គ្រងរបស់អ្នក។ Token មួយប្រើបានតែម្តង។';

  @override
  String get loginPaste => 'បិទភ្ជាប់';

  @override
  String get loginScanQr => 'ស្កេនកូដ QR';

  @override
  String get scanUploadQr => 'បង្ហោះរូបភាព QR';

  @override
  String get scanUploadInvalid =>
      'រកមិនឃើញកូដ QR ចូលប្រើក្នុងរូបភាពនេះទេ។ សូមជ្រើសរើសរូបភាពផ្សេង ឬសុំពីអ្នកគ្រប់គ្រងរបស់អ្នក។';

  @override
  String get loginScanInstruction =>
      'តម្រង់កាមេរ៉ារបស់អ្នកទៅកាន់កូដ QR ចូលប្រើ ពីអ្នកគ្រប់គ្រងរបស់អ្នក។';

  @override
  String get loginScanInvalid =>
      'នេះមិនមែនជាកូដ QR សម្រាប់ចូលប្រើទេ។ សូមសុំពីអ្នកគ្រប់គ្រងរបស់អ្នក។';

  @override
  String get loginButton => 'ចូលប្រើ';

  @override
  String get loginErrorMissingCredentials => 'សូមបញ្ចូលអ៊ីមែល និងពាក្យសម្ងាត់។';

  @override
  String get loginErrorMissingToken => 'សូមបញ្ចូល Token ចូលប្រើ។';

  @override
  String get loginErrorInvalidEmail =>
      'អ៊ីមែលនេះមិនត្រឹមត្រូវទេ។ សូមពិនិត្យ រួចព្យាយាមម្តងទៀត។';

  @override
  String get loginErrorWrongCredentials =>
      'អ៊ីមែល ឬពាក្យសម្ងាត់មិនត្រឹមត្រូវ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get loginErrorDeactivated =>
      'គណនីរបស់អ្នកលែងដំណើរការហើយ។ សូមទាក់ទងអ្នកគ្រប់គ្រងរបស់អ្នក។';

  @override
  String get loginErrorTooManyAttempts =>
      'អ្នកបានព្យាយាមច្រើនដងពេក។ សូមរង់ចាំពីរបីនាទី រួចព្យាយាមម្តងទៀត។';

  @override
  String get loginErrorNetwork =>
      'មិនអាចភ្ជាប់បានទេ។ សូមពិនិត្យអ៊ីនធឺណិត រួចព្យាយាមម្តងទៀត។';

  @override
  String get loginErrorTokenInvalid =>
      'Token នេះមិនត្រឹមត្រូវទេ។ សូមចម្លងវាម្តងទៀត ឬសុំ Token ថ្មីពីអ្នកគ្រប់គ្រង។';

  @override
  String get loginErrorTokenUsed =>
      'Token នេះត្រូវបានប្រើរួចហើយ។ សូមសុំ Token ថ្មីពីអ្នកគ្រប់គ្រង។';

  @override
  String get loginErrorTokenExpired =>
      'Token នេះផុតកំណត់ហើយ។ សូមសុំ Token ថ្មីពីអ្នកគ្រប់គ្រង។';

  @override
  String get loginErrorUnknown => 'មិនអាចចូលប្រើបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get loginOr => 'ឬ';

  @override
  String get loginGoogle => 'បន្តជាមួយ Google';

  @override
  String get loginApple => 'បន្តជាមួយ Apple';

  @override
  String get loginForgotPassword => 'ភ្លេចពាក្យសម្ងាត់?';

  @override
  String get loginShowPassword => 'បង្ហាញពាក្យសម្ងាត់';

  @override
  String get loginHidePassword => 'លាក់ពាក្យសម្ងាត់';

  @override
  String get loginInProgress => 'សូមរង់ចាំ';

  @override
  String get loginErrorMissingEmail =>
      'សូមបញ្ចូលអ៊ីមែលរបស់អ្នកជាមុនសិន ដើម្បីទទួលតំណកំណត់ពាក្យសម្ងាត់ថ្មី។';

  @override
  String loginResetSent(String email) {
    return 'ប្រសិនបើ $email មានគណនី យើងបានផ្ញើតំណសម្រាប់កំណត់ពាក្យសម្ងាត់ថ្មី។ សូមពិនិត្យប្រអប់ Spam ផងដែរ។';
  }

  @override
  String get dailySales => 'ការលក់ប្រចាំថ្ងៃ';

  @override
  String get dailySalesRefresh => 'ផ្ទុកការលក់ឡើងវិញ';

  @override
  String get dailySalesError => 'មិនអាចផ្ទុកការលក់បានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get netSales => 'ការលក់សុទ្ធ';

  @override
  String get grossSales => 'ការលក់សរុប';

  @override
  String get salesDiscount => 'បញ្ចុះតម្លៃ';

  @override
  String get salesPaid => 'បានបង់';

  @override
  String get salesUnpaid => 'មិនទាន់បង់';

  @override
  String get salesBills => 'វិក្កយបត្រ';

  @override
  String previousDayAmount(String amount) {
    return 'ថ្ងៃមុន៖ $amount';
  }

  @override
  String get dailyExpenses => 'ចំណាយប្រចាំថ្ងៃ';

  @override
  String get dailyExpensesRefresh => 'ផ្ទុកចំណាយឡើងវិញ';

  @override
  String get dailyExpensesError => 'មិនអាចផ្ទុកចំណាយបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get totalExpenses => 'ចំណាយសរុប';

  @override
  String get expensesTheRest => 'ផ្សេងៗទៀត';

  @override
  String get deleteAccount => 'លុបគណនី';

  @override
  String get deleteAccountInfo =>
      'វានឹងលុបការចូល ប្រវត្តិរូប និងរូបថតរបស់អ្នក ហើយដកអ្នកចេញពីហាងទាំងអស់។ មិនអាចត្រឡប់វិញបានទេ។';

  @override
  String get deleteAccountEmployeeInfo =>
      'ហាងរបស់អ្នកគ្រប់គ្រងគណនីនេះ ដូច្នេះយើងនឹងស្នើឱ្យហាងលុបវា។ អ្នកនៅតែអាចប្រើកម្មវិធីបានរហូតដល់ហាងលុប។';

  @override
  String get deleteAccountKept =>
      'ហាងរក្សាទុកកំណត់ត្រារបស់ខ្លួន ដូចជាការលក់ វត្តមាន និងប្រាក់ខែ។';

  @override
  String get deleteAccountPassword => 'បញ្ចូលពាក្យសម្ងាត់ដើម្បីបញ្ជាក់';

  @override
  String get deleteAccountAppleHint =>
      'អ្នកនឹងចូលតាម Apple ម្តងទៀត ដើម្បីបញ្ជាក់ថាជាអ្នក។';

  @override
  String get deleteAccountGoogleHint =>
      'អ្នកនឹងចូលតាម Google ម្តងទៀត ដើម្បីបញ្ជាក់ថាជាអ្នក។';

  @override
  String get deleteAccountConfirm => 'លុបគណនីរបស់អ្នក?';

  @override
  String get deleteAccountConfirmMessage => 'មិនអាចត្រឡប់វិញបានទេ។';

  @override
  String get deleteAccountRequestConfirm => 'ស្នើឱ្យហាងលុបគណនីរបស់អ្នក?';

  @override
  String get deleteAccountSendRequest => 'ផ្ញើសំណើ';

  @override
  String get deleteAccountRequested =>
      'បានផ្ញើសំណើហើយ។ គណនីរបស់អ្នកនឹងត្រូវលុប ពេលហាងយល់ព្រម។';

  @override
  String get deleteAccountDone => 'គណនីរបស់អ្នកត្រូវបានលុប។';

  @override
  String get deleteAccountErrorNoPassword => 'សូមបញ្ចូលពាក្យសម្ងាត់។';

  @override
  String get deleteAccountErrorWrongPassword =>
      'ពាក្យសម្ងាត់មិនត្រឹមត្រូវទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get deleteAccountErrorWrongAccount =>
      'នេះជាគណនីផ្សេង។ សូមជ្រើសរើសគណនីដែលអ្នកបានចូល។';

  @override
  String deleteAccountErrorOwnsStore(String stores) {
    return 'អ្នកជាម្ចាស់តែម្នាក់គត់នៃ៖ $stores។ សូមបន្ថែមម្ចាស់ម្នាក់ទៀត ឬលុបហាងក្នុង Kottra POS ជាមុនសិន។';
  }

  @override
  String get deleteAccountErrorUnknown =>
      'មិនអាចលុបគណនីបានទេ។ សូមព្យាយាមម្តងទៀត។';
}
