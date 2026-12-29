// The notes under the figures of a row of facts stand level. Under an amount
// with cents the note stood 3 px lower than under a count, and under a figure
// set smaller to fit it stood higher.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  for (final (name, width, columns, facts) in [
    (
      'an amount beside a count',
      600.0,
      LedgerFactColumns.two,
      const [
        LedgerFact.money('Billed', 4120.5, note: 'this week'),
        LedgerFact('Hours', '38', note: 'this week'),
      ],
    ),
    (
      'three, one too wide for its column',
      390.0,
      LedgerFactColumns.three,
      const [
        LedgerFact.money('Billed', 4120950.5, note: 'week'),
        LedgerFact('Hours', '38', note: 'week'),
        LedgerFact.money('Open', 12, note: 'week'),
      ],
    ),
  ]) {
    testWidgets(name, (tester) async {
      tester.view.physicalSize = Size(width, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
          home: Align(
            alignment: Alignment.topLeft,
            child: LedgerFacts(facts: facts, columns: columns),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final notes = find.text(facts.first.note);
      final tops = [
        for (var i = 0; i < facts.length; i++)
          tester.getTopLeft(notes.at(i)).dy,
      ];
      expect(tops, everyElement(closeTo(tops.first, .01)));
    });
  }
}
