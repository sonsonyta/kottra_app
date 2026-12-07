import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/models/pending_attendance_action.dart';

void main() {
  test('a queued action keeps its location accuracy across a restart', () {
    const action = PendingAttendanceAction(
      localId: 'local-1',
      kind: PendingAttendanceKind.checkIn,
      storeId: 'store-1',
      employeeId: 'emp-1',
      clientEventAt: 1000,
      latitude: 11.55,
      longitude: 104.92,
      accuracyMeters: 42.5,
    );

    final restored = PendingAttendanceAction.fromJson(action.toJson());

    expect(restored.accuracyMeters, 42.5);
    expect(restored.copyWith(attempts: 1).accuracyMeters, 42.5);
  });

  test('actions queued by older builds have no accuracy', () {
    final restored = PendingAttendanceAction.fromJson({
      'localId': 'local-1',
      'kind': 'checkIn',
      'storeId': 'store-1',
      'employeeId': 'emp-1',
      'clientEventAt': 1000,
      'latitude': 11.55,
      'longitude': 104.92,
    });

    expect(restored.accuracyMeters, isNull);
  });
}
