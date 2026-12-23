import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/models/attendance_record.dart';
import 'package:kottra_app/screens/tabs/shared_widgets.dart';
import 'package:kottra_app/theme/app_theme.dart';

void main() {
  setUpAll(initializeDateFormatting);

  const khmer = {
    AttendanceStatus.present: 'មកធ្វើការ',
    AttendanceStatus.late: 'យឺត',
    AttendanceStatus.absent: 'អវត្តមាន',
    AttendanceStatus.leave: 'ឈប់សម្រាក',
    AttendanceStatus.holiday: 'ថ្ងៃឈប់បុណ្យ',
    AttendanceStatus.dayOff: 'ថ្ងៃឈប់',
  };

  Future<void> pump(
    WidgetTester tester,
    String language,
    AttendanceStatus status, {
    DateTime? checkIn,
    DateTime? checkOut,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: buildLightTheme(),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AttendanceListItem(
            record: AttendanceRecord(
              id: '1',
              storeId: 's',
              employeeId: 'e',
              employeeName: 'n',
              date: Timestamp.fromDate(DateTime(2026, 11, 1)),
              status: status,
              checkIn: checkIn,
              checkOut: checkOut,
            ),
          ),
        ),
      ),
    );
  }

  for (final status in AttendanceStatus.values) {
    for (final (language, label) in [
      ('en', status.value),
      ('km', khmer[status]!),
    ]) {
      testWidgets('${status.name} badge in $language', (tester) async {
        await pump(tester, language, status);
        // A leave row without a note repeats the badge text in Khmer.
        expect(find.text(label), findsAtLeast(1));
      });
    }
  }

  for (final (language, status, detail) in [
    ('en', AttendanceStatus.absent, 'No attendance recorded'),
    ('km', AttendanceStatus.absent, 'មិនមានកំណត់ត្រាវត្តមាន'),
    ('km', AttendanceStatus.leave, 'ឈប់សម្រាក'),
    ('km', AttendanceStatus.holiday, 'ថ្ងៃឈប់សម្រាកសាធារណៈ'),
    ('km', AttendanceStatus.dayOff, 'ថ្ងៃឈប់តាមកាលវិភាគ'),
  ]) {
    testWidgets('${status.name} detail in $language', (tester) async {
      await pump(tester, language, status);
      expect(find.text(detail), findsAtLeast(1));
    });
  }

  for (final (language, inLabel, outLabel, duration) in [
    ('en', 'In: ', 'Out: ', '8h 05m'),
    ('km', 'ចូល: ', 'ចេញ: ', '8 ម៉ោង 05 នាទី'),
  ]) {
    testWidgets('times and duration in $language fit a narrow phone',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      await pump(
        tester,
        language,
        AttendanceStatus.present,
        checkIn: DateTime(2026, 11, 1, 8),
        checkOut: DateTime(2026, 11, 1, 16, 5),
      );
      expect(find.textContaining(inLabel), findsOneWidget);
      expect(find.textContaining(outLabel), findsOneWidget);
      expect(find.text(duration), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
