/// A table's cells that are widgets: they show at every width, and a screen
/// reader hears them.
library;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'support/plain_page.dart';

void main() {
  Future<void> show(
    WidgetTester tester, {
    required double width,
    required List<ExpressiveTableRow> rows,
  }) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: expressivePages,
        home: ExpressiveHost(
          brightness: Brightness.light,
          child: Center(
            child: SizedBox(
              width: width,
              child: ExpressiveTable(
                columns: const [
                  ExpressiveTableColumn(Text('Plant')),
                  ExpressiveTableColumn(Text('Water'), numeric: true),
                  ExpressiveTableColumn(Text('Light')),
                  ExpressiveTableColumn(Text('State')),
                ],
                rows: rows,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // What is heard, one entry for each node.
  List<String> heard(WidgetTester tester) => [
    for (final node in tester.semantics.simulatedAccessibilityTraversal())
      node.label.replaceAll('\n', ', '),
  ];

  const sun = SizedBox.square(dimension: 24, key: ValueKey('sun'));

  for (final (at, width) in [('narrow', 320.0), ('wide', 760.0)]) {
    for (final presses in [false, true]) {
      final name = '$at, ${presses ? 'pressed' : 'still'}';

      testWidgets('$name: a row of words is heard once', (tester) async {
        await show(
          tester,
          width: width,
          rows: [
            ExpressiveTableRow(const [
              'Fern',
              '200 ml',
              'Shade',
              'Thirsty',
            ], onPressed: presses ? () {} : null),
          ],
        );
        expect(heard(tester), [
          'Plant: Fern, Water: 200 ml, Light: Shade, State: Thirsty',
        ]);
      });

      testWidgets('$name: every widget cell shows and is heard', (
        tester,
      ) async {
        await show(
          tester,
          width: width,
          rows: [
            ExpressiveTableRow([
              const Text('Fern'),
              '200 ml',
              Semantics(label: 'Half shade', child: sun),
              const Text('Thirsty'),
            ], onPressed: presses ? () {} : null),
          ],
        );
        expect(find.text('Fern'), findsOne);
        expect(find.byKey(const ValueKey('sun')), findsOne);
        expect(find.text('Thirsty'), findsOne);
        final row = heard(tester).single;
        var from = 0;
        for (final words in [
          'Plant',
          'Fern',
          'Water: 200 ml',
          'Light',
          'Half shade',
          'State',
          'Thirsty',
        ]) {
          from = row.indexOf(words, from);
          expect(from, isNonNegative, reason: '"$words" in "$row"');
        }
      });

      testWidgets('$name: a button in a cell is a node of its own', (
        tester,
      ) async {
        var opened = 0, watered = 0;
        await show(
          tester,
          width: width,
          rows: [
            ExpressiveTableRow([
              'Fern',
              '200 ml',
              'Shade',
              ExpressiveIconButton(
                const Icon(ExpressiveSymbols.add),
                tooltip: 'Water it',
                onPressed: () => watered++,
              ),
            ], onPressed: presses ? () => opened++ : null),
          ],
        );
        final button = tester.semantics
            .simulatedAccessibilityTraversal()
            .firstWhere((n) => '${n.label}${n.tooltip}'.contains('Water it'));
        expect(button.label, isNot(contains('Fern')));
        expect(
          button.getSemanticsData().hasAction(SemanticsAction.tap),
          isTrue,
        );
        expect(heard(tester).join(' | '), contains('Plant: Fern'));
        await tester.tap(find.byType(ExpressiveIconButton));
        expect((opened, watered), (0, 1));
      });
    }
  }
}
