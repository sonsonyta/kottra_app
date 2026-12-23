import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/models/salary_advance.dart';
import 'package:kottra_app/widgets/status_filtered_list.dart';

typedef _Req = ({String name, String status});

const List<_Req> _requests = [
  (name: 'Dara', status: 'Pending'),
  (name: 'Sok', status: 'Approved'),
  (name: 'Lina', status: 'Pending'),
];

Widget _list(List<_Req> items) => StatusFilteredList(
      items: items,
      statuses: [for (final s in AdvanceStatus.values) s.value],
      statusOf: (r) => r.status,
      itemBuilder: (_, r) => Text(r.name),
    );

Widget _app(Widget body, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: body),
    );

void main() {
  testWidgets('shows everything first, then only the chosen status',
      (tester) async {
    await tester.pumpWidget(_app(_list(_requests)));
    expect(find.text('All (3)'), findsOneWidget);
    for (final r in _requests) {
      expect(find.text(r.name), findsOneWidget);
    }

    await tester.tap(find.text('Pending (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Dara'), findsOneWidget);
    expect(find.text('Lina'), findsOneWidget);
    expect(find.text('Sok'), findsNothing);

    await tester.tap(find.text('All (3)'));
    await tester.pumpAndSettle();
    expect(find.text('Sok'), findsOneWidget);
  });

  testWidgets('says so when no request has the chosen status', (tester) async {
    await tester.pumpWidget(_app(_list(_requests)));
    await tester.tap(find.text('Rejected (0)'));
    await tester.pumpAndSettle();
    expect(find.text('No requests match this filter.'), findsOneWidget);
  });

  testWidgets('a request leaves the Pending filter once it is actioned',
      (tester) async {
    await tester.pumpWidget(_app(_list(_requests)));
    await tester.tap(find.text('Pending (2)'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(_app(_list([
      (name: 'Dara', status: 'Approved'),
      ..._requests.skip(1),
    ])));
    await tester.pumpAndSettle();
    expect(find.text('Pending (1)'), findsOneWidget);
    expect(find.text('Dara'), findsNothing);
    expect(find.text('Lina'), findsOneWidget);
  });

  testWidgets('keeps the filter when switching tabs', (tester) async {
    await tester.pumpWidget(_app(DefaultTabController(
      length: 2,
      child: Column(children: [
        const TabBar(tabs: [Tab(text: 'One'), Tab(text: 'Two')]),
        Expanded(
          child: TabBarView(children: [_list(_requests), const Text('other')]),
        ),
      ]),
    )));
    await tester.tap(find.text('Pending (2)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('One'));
    await tester.pumpAndSettle();
    expect(find.text('Dara'), findsOneWidget);
    expect(find.text('Sok'), findsNothing);
  });

  testWidgets('fits a narrow phone in Khmer', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(_list(_requests), locale: const Locale('km')));
    expect(tester.takeException(), isNull);
    expect(find.text('ទាំងអស់ (3)'), findsOneWidget);
  });
}
