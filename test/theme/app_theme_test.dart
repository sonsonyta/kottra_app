import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/theme/app_theme.dart';

void main() {
  for (final (name, theme) in [
    ('light', buildLightTheme()),
    ('dark', buildDarkTheme()),
  ]) {
    testWidgets('$name theme falls back to the Khmer font everywhere',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: DefaultTabController(
            length: 1,
            child: Scaffold(
              appBar: AppBar(
                title: const Text('ច្បាប់'),
                bottom: const TabBar(tabs: [Tab(text: 'សំណើ')]),
              ),
              body: Column(
                children: [
                  const Text('វត្តមាន', style: TextStyle(fontSize: 12)),
                  FilledButton(onPressed: () {}, child: const Text('ចូល')),
                  ChoiceChip(
                    label: const Text('ទាំងអស់'),
                    selected: false,
                    labelStyle: const TextStyle(fontSize: 13),
                    onSelected: (_) {},
                  ),
                  const TextField(
                    decoration: InputDecoration(labelText: 'ឈ្មោះ'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      for (final text in ['ច្បាប់', 'សំណើ', 'វត្តមាន', 'ចូល', 'ទាំងអស់', 'ឈ្មោះ']) {
        final paragraph = tester.widget<RichText>(
          find.descendant(
            of: find.text(text),
            matching: find.byType(RichText),
          ),
        );
        expect(
          paragraph.text.style?.fontFamilyFallback,
          kKhmerFontFallback,
          reason: text,
        );
      }
    });
  }

  testWidgets('the Khmer font is bundled', (tester) async {
    final manifest = await rootBundle.loadString('FontManifest.json');
    expect(manifest, contains(kKhmerFontFallback.last));
  });
}
