class FeatureFlags {
  /// Toggle this to enable or disable the Payroll feature across the app.
  static const bool enablePayroll = true;

  /// Toggle this to enable or disable the Leave Request feature across the app.
  static const bool enableLeaveRequest = true;

  /// Toggle this to enable or disable the Salary Advance request feature.
  static const bool enableSalaryAdvance = true;

  /// Toggle this to enable or disable the Late Excuse request feature, where an
  /// employee asks HR to forgive a late arrival so it isn't deducted from pay.
  static const bool enableLateExcuse = true;

  /// Toggle the Early Leave request feature: an employee asks in advance to
  /// leave before the end of a shift; approved days aren't deducted.
  static const bool enableEarlyLeave = true;

  /// Toggle this to enable or disable the Schedule (days off & holidays) screen.
  static const bool enableSchedule = true;

  /// Toggle the daily sales card on the management Home tab.
  static const bool enableDailySales = true;

  /// Toggle the daily expenses card on the management Home tab. Needs the
  /// `getMultiStoreExpenses` Cloud Function deployed.
  static const bool enableDailyExpenses = true;

  /// Master switch for QR-code attendance. When false, check-in/out is always
  /// the plain tap button regardless of the store's `attendanceMethod` setting.
  /// When true, the store's setting decides between the button and QR scanning.
  static const bool enableQrAttendance = true;

  /// Master switch for requiring a photo on check-in/out. When false, no photo
  /// is ever requested regardless of the store's `requirePhotoOnAttendance`
  /// setting. When true, the store's setting decides.
  static const bool enableAttendancePhoto = true;

  /// Toggle "Continue with Google" on the login screen. The App Store requires
  /// [enableAppleLogin] with it.
  static const bool enableGoogleLogin = false;

  /// Toggle "Continue with Apple" on the login screen (iOS only). First
  /// turn on Sign in with Apple for the App ID and add
  /// `com.apple.developer.applesignin` back to Runner.entitlements.
  static const bool enableAppleLogin = false;

  /// Toggle "Delete account" across the app. Needs the `deleteMyAccount` Cloud
  /// Function deployed.
  static const bool enableAccountDeletion = false;
}
