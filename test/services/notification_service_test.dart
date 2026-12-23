import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/services/notification_service.dart';

void main() {
  final service = NotificationService.instance;

  setUp(() => service.pendingTap.value = null);

  test('a leave notification tap leads to the leave list', () {
    service.handleTap('leave');
    expect(service.pendingTap.value, NotificationTapTarget.leaves);
  });

  test('taps with no type or an unknown type only open the app', () {
    service.handleTap(null);
    service.handleTap('something_else');
    expect(service.pendingTap.value, isNull);
  });

  test('an unrelated tap does not drop a leave tap still waiting', () {
    service.handleTap('leave');
    service.handleTap(null);
    expect(service.pendingTap.value, NotificationTapTarget.leaves);
  });

  test('a second tap notifies again once the first is handled', () {
    var calls = 0;
    void listener() => calls++;
    service.pendingTap.addListener(listener);
    addTearDown(() => service.pendingTap.removeListener(listener));

    service.handleTap('leave');
    service.pendingTap.value = null;
    service.handleTap('leave');
    expect(calls, 3);
  });
}
