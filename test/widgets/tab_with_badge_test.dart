import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/screens/management/management_widgets.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';

void main() {
  testWidgets('four Khmer tabs with large counts fit a narrow phone',
      (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            bottom: TabBar(
              tabs: [
                for (final label in ['ឈប់សម្រាក', 'យឺត', 'ចេញមុន', 'បុរេប្រទាន'])
                  TabWithBadge(label: label, count: 128, color: AppColors.light),
              ],
            ),
          ),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
    expect(find.text('128'), findsNWidgets(4));
  });
}
