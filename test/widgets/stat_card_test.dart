import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/widgets/stat_card.dart';

StatCard _card(String label) => StatCard(
      value: '8',
      label: label,
      color: Colors.blue,
      background: Colors.white,
      icon: Icons.check_circle_rounded,
    );

void main() {
  testWidgets('every card is the same size, even when one label wraps',
      (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ListView(children: [
          StatCardGrid(rows: [
            [for (final l in ['A', 'B', 'C', 'D']) _card(l)],
            [_card('Not checked in yet'), _card('E'), _card('F'), _card('G')],
          ]),
        ]),
      ),
    ));
    expect(tester.takeException(), isNull);
    final sizes = {
      for (final e in find.byType(StatCard).evaluate()) e.size!,
    };
    expect(sizes, hasLength(1));
  });
}
