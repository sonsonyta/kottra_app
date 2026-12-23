import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/widgets/pill_bottom_nav.dart';

const _items = [
  PillNavItem(icon: Icons.home_rounded, label: 'Home'),
  PillNavItem(icon: Icons.inbox_rounded, label: 'Requests', badge: 3),
  PillNavItem(icon: Icons.account_circle, label: 'Profile'),
];

void main() {
  /// A bar whose selection follows taps; the choices are added to [log].
  Widget nav(List<int> log) {
    var index = 0;
    return MaterialApp(
      home: StatefulBuilder(
        builder: (context, setState) => Scaffold(
          bottomNavigationBar: PillBottomNav(
            items: _items,
            currentIndex: index,
            onTap: (i) => setState(() => log.add(index = i)),
          ),
        ),
      ),
    );
  }

  Offset tabCenter(WidgetTester tester, String label) =>
      tester.getCenter(find.text(label).first);

  testWidgets('tapping a tab selects it once and the lens comes to rest',
      (tester) async {
    final log = <int>[];
    await tester.pumpWidget(nav(log));
    await tester.tapAt(tabCenter(tester, 'Profile'));
    await tester.pumpAndSettle();
    expect(log, [2]);
    await tester.tapAt(tabCenter(tester, 'Profile'));
    await tester.pumpAndSettle();
    expect(log, [2]);
  });

  testWidgets('dragging the lens selects only the tab it is dropped on',
      (tester) async {
    final log = <int>[];
    await tester.pumpWidget(nav(log));
    final gesture =
        await tester.startGesture(tabCenter(tester, 'Home'));
    for (final label in ['Requests', 'Profile', 'Requests']) {
      await gesture.moveTo(tabCenter(tester, label));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(log, isEmpty);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(log, [1]);
  });

  testWidgets('each tab is announced once, with its state', (tester) async {
    final semantics = tester.ensureSemantics();
    final log = <int>[];
    await tester.pumpWidget(nav(log));
    expect(find.bySemanticsLabel(RegExp('Home')), findsOneWidget);
    final requests = find.bySemanticsLabel(RegExp('Requests'));
    expect(requests, findsOneWidget);
    tester.semantics.tap(find.semantics.byLabel(RegExp('Requests')));
    await tester.pumpAndSettle();
    expect(log, [1]);
    expect(tester.getSemantics(requests),
        isSemantics(isButton: true, isSelected: true));
    semantics.dispose();
  });

  testWidgets('the last list item can scroll clear of the bar', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        extendBody: true,
        // Nested, like the manager tabs.
        body: Scaffold(
          body: Builder(
            builder: (context) => ListView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                for (var i = 0; i < 30; i++)
                  SizedBox(height: 50, child: Text('row $i')),
              ],
            ),
          ),
        ),
        bottomNavigationBar:
            PillBottomNav(items: _items, currentIndex: 0, onTap: (_) {}),
      ),
    ));
    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.text('row 29')).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(PillBottomNav)).dy),
    );
  });
}
