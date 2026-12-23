import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/l10n/app_localizations_km.dart';

/// [text] as laid out in the Home quick action label style, line by line.
List<String> _lines(String text, double width) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: const TextStyle(
        fontFamily: 'KantumruyPro',
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: width);
  final lines = <String>[];
  var offset = 0;
  while (offset < text.length) {
    final line = painter.getLineBoundary(TextPosition(offset: offset));
    lines.add(text.substring(line.start, line.end).replaceAll(RegExp('[\u200B\u2060]'), ''));
    offset = line.end;
  }
  painter.dispose();
  return lines;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('KantumruyPro')
      ..addFont(rootBundle.load('assets/fonts/KantumruyPro-Bold.ttf'));
    await loader.load();
  });

  final l10n = AppLocalizationsKm();
  for (final (name, label, words) in [
    ('Request Leave', l10n.requestLeave, ['ស្នើសុំ', 'ឈប់សម្រាក']),
    ('Request Advance', l10n.requestAdvance, ['ស្នើសុំ', 'បុរេប្រទាន']),
    ('Early Leave', l10n.earlyLeaveTitle, ['សុំចេញ', 'មុនម៉ោង']),
  ]) {
    test('$name wraps between words, not inside one', () {
      // Tile label widths on 360, 375 and 402 point wide phones. A label that
      // fits stays on one line.
      for (final width in [75.0, 80.0, 89.0]) {
        expect(
          _lines(label, width),
          anyOf(equals(words), equals([words.join()])),
          reason: '$width',
        );
      }
      // Narrow enough that every label has to wrap.
      expect(_lines(label, 70), words);
      expect(_lines(label, 300), hasLength(1));
    });
  }
}
