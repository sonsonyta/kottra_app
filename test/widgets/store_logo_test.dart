import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/widgets/store_logo.dart';

const _png =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

void main() {
  Future<void> pump(WidgetTester tester, String? logo) => tester.pumpWidget(
        MaterialApp(
          home: Center(child: StoreLogo(logo: logo, color: Colors.blue)),
        ),
      );

  testWidgets('shows a base64 data URL logo', (tester) async {
    await tester.runAsync(() async {
      await pump(tester, _png);
      final image = tester.widget<Image>(find.byType(Image)).image;
      await precacheImage(image, tester.element(find.byType(StoreLogo)));
    });
    await tester.pump();

    expect(find.byType(RawImage), findsOneWidget);
    expect(find.byIcon(Icons.store_rounded), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses the network for http URLs', (tester) async {
    await pump(tester, 'https://example.com/logo.png');
    expect(tester.widget<Image>(find.byType(Image)).image, isA<NetworkImage>());
  });

  testWidgets('falls back to the store icon', (tester) async {
    for (final logo in [null, '', 'data:image/png;base64,%%%', 'nonsense']) {
      await pump(tester, logo);
      expect(find.byIcon(Icons.store_rounded), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    }
  });
}
