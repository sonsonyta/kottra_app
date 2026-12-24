import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/screens/scan/scan_screen.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

const String _channelPrefix = 'dev.steenbakker.mobile_scanner/scanner';

/// A working camera, with event channels that behave like Android's: one
/// active stream per channel, and an error for cancelling when there is none.
void _fakeAndroidCamera(WidgetTester tester) {
  final messenger = tester.binding.defaultBinaryMessenger;

  const MethodChannel camera = MethodChannel('$_channelPrefix/method');
  int textureId = 0;
  messenger.setMockMethodCallHandler(
    camera,
    (MethodCall call) async => switch (call.method) {
      'state' => 1,
      'start' => <String, Object?>{
        'textureId': ++textureId,
        'cameraDirection': (call.arguments as Map)['facing'],
        'numberOfCameras': 2,
        'currentTorchState': 0,
        'size': <String, double>{'width': 480, 'height': 640},
        'handlesCropAndRotation': false,
        'naturalDeviceOrientation': 'PORTRAIT_UP',
        'sensorOrientation': 90,
      },
      _ => null,
    },
  );
  addTearDown(() => messenger.setMockMethodCallHandler(camera, null));

  for (final String name in <String>['event', 'deviceOrientation']) {
    final MethodChannel events = MethodChannel('$_channelPrefix/$name');
    bool active = false;
    messenger.setMockMethodCallHandler(events, (MethodCall call) async {
      if (call.method == 'cancel' && !active) {
        throw PlatformException(
          code: 'error',
          message: 'No active stream to cancel',
        );
      }
      active = call.method == 'listen';
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(events, null));
  }
}

void main() {
  testWidgets(
    'leaving after switching cameras cancels each stream only once',
    (WidgetTester tester) async {
      _fakeAndroidCamera(tester);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () => Navigator.of(context).push<String>(
                MaterialPageRoute<String>(
                  builder: (_) => ScanScreen(
                    title: 'Scan',
                    instruction: 'Point at the code',
                    validate: (_) => null,
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(Texture), findsOneWidget);

      await tester.tap(find.byTooltip('Switch camera'));
      await tester.pumpAndSettle();
      final MobileScannerState state = tester
          .widget<MobileScanner>(find.byType(MobileScanner))
          .controller!
          .value;
      expect(state.cameraDirection, CameraFacing.front);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(ScanScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
