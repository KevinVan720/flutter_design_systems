/// A pressed row's cells that are widgets: a screen reader hears them under
/// their column's name, and reaches a button in one.
library;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadNeumorphicFonts);

  Future<void> show(
    WidgetTester tester, {
    required double width,
    required NeumorphicTableRow row,
  }) async {
    await tester.pumpWidget(
      neumorphicApp(
        SizedBox(
          width: width,
          child: NeumorphicTable(
            columns: const [
              NeumorphicTableColumn(label: Text('Plant')),
              NeumorphicTableColumn(label: Text('Water'), numeric: true),
              NeumorphicTableColumn(label: Text('State')),
            ],
            rows: [row],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // What is heard of the row, one entry for each node.
  List<String> heard(WidgetTester tester) => [
    for (final node in tester.semantics.simulatedAccessibilityTraversal())
      node.label.replaceAll('\n', ' '),
  ].where((words) => words.contains('Fern')).toList();

  for (final (at, width) in [('narrow', 340.0), ('wide', 720.0)]) {
    testWidgets('$at: a row of words is heard in one line', (tester) async {
      await show(
        tester,
        width: width,
        row: NeumorphicTableRow(const [
          'Fern',
          '200 ml',
          'Thirsty',
        ], onPressed: () {}),
      );
      expect(heard(tester), ['Plant: Fern, Water: 200 ml, State: Thirsty']);
    });

    testWidgets('$at: a cell that is a widget is heard under its column', (
      tester,
    ) async {
      await show(
        tester,
        width: width,
        row: NeumorphicTableRow([
          const Text('Fern'),
          '200 ml',
          Semantics(
            label: 'Thirsty',
            child: const SizedBox.square(dimension: 20),
          ),
        ], onPressed: () {}),
      );
      final row = heard(tester).single;
      var from = 0;
      for (final words in [
        'Plant',
        'Fern',
        'Water',
        '200 ml',
        'State',
        'Thirsty',
      ]) {
        from = row.indexOf(words, from);
        expect(from, isNonNegative, reason: '"$words" in "$row"');
      }
    });

    testWidgets('$at: a button in a cell is reached and pressed by itself', (
      tester,
    ) async {
      var opened = 0, watered = 0;
      await show(
        tester,
        width: width,
        row: NeumorphicTableRow([
          'Fern',
          '200 ml',
          NeumorphicButton.text(
            onPressed: () => watered++,
            child: const Text('Water it'),
          ),
        ], onPressed: () => opened++),
      );
      final button = tester.semantics
          .simulatedAccessibilityTraversal()
          .where((node) => node.label == 'Water it')
          .single;
      expect(button.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      tester.binding.performSemanticsAction(
        SemanticsActionEvent(
          type: SemanticsAction.tap,
          nodeId: button.id,
          viewId: tester.view.viewId,
        ),
      );
      await tester.pumpAndSettle();
      expect((opened, watered), (0, 1));
      expect(heard(tester).single, contains('Fern'));
      await tester.tap(find.text('Fern'));
      expect((opened, watered), (1, 1));
    });

    testWidgets("$at: a row's own label stands for the whole row", (
      tester,
    ) async {
      await show(
        tester,
        width: width,
        row: NeumorphicTableRow(
          const [Text('Fern'), '200 ml', 'Thirsty'],
          semanticLabel: 'Fern, thirsty',
          onPressed: () {},
        ),
      );
      expect(heard(tester), ['Fern, thirsty']);
    });
  }
}
