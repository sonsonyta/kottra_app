import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/models/hr_employee.dart';
import 'package:kottra_app/screens/tabs/home/check_in_card.dart';
import 'package:kottra_app/theme/app_theme.dart';
import 'package:kottra_app/view_models/attendance_view_model.dart';

/// A finished 8h 05m shift; only what the card reads is implemented.
class _FakeAttendanceViewModel extends Fake implements AttendanceViewModel {
  _FakeAttendanceViewModel({required this.hasPendingSync});

  @override
  final bool hasPendingSync;
  @override
  bool get isSyncing => false;
  @override
  bool get usesQrAttendance => false;
  @override
  bool get isCheckedIn => false;
  @override
  DateTime? get checkInTime => DateTime(2026, 11, 2, 8);
  @override
  DateTime? get checkOutTime => DateTime(2026, 11, 2, 16, 5);
  @override
  bool get isOnLeave => false;
  @override
  bool get isAbsent => false;
  @override
  bool get isDayOff => false;
  @override
  bool get isActionLoading => false;
  @override
  bool get isCheckOutLocked => false;
  @override
  bool get isLateCheckIn => false;
  @override
  bool get isEarlyCheckOut => false;
  @override
  AttendanceRecord? get todayRecord => null;
  @override
  CheckInAvailability get checkInAvailability => CheckInAvailability.open;
  @override
  DateTime? get checkInWindowTime => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The default test font is far wider than a real one, so Kantumruy also
  // stands in for the system font that draws digits and English.
  setUpAll(() async {
    for (final family in ['KantumruyPro', 'Roboto']) {
      final loader = FontLoader(family);
      for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
        loader.addFont(
          rootBundle.load('assets/fonts/KantumruyPro-$weight.ttf'),
        );
      }
      await loader.load();
    }
  });

  for (final (language, duration, pending) in [
    ('en', '8h 05m', 'Pending sync'),
    ('km', '8 ម៉ោង 05 នាទី', 'កំពុងរង់ចាំសមកាលកម្ម'),
  ]) {
    for (final width in [320.0, 402.0]) {
      for (final hasPendingSync in [false, true]) {
        testWidgets(
            'running time in $language at $width, pending: $hasPendingSync',
            (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 700);
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: buildLightTheme(),
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: CheckInCard(
                    attendanceViewModel: _FakeAttendanceViewModel(
                      hasPendingSync: hasPendingSync,
                    ),
                  ),
                ),
              ),
            ),
          );
          expect(find.text(duration), findsOneWidget);
          expect(
            find.text(pending),
            hasPendingSync ? findsOneWidget : findsNothing,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
