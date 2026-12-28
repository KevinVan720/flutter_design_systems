import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'support.dart';

// A table takes the room its words need, and no more than its place has while
// they fit; only then does it scroll sideways.
void main() {
  const table = HyperTable(
    columns: [
      HyperTableColumn(label: Text('Name'), flex: 2),
      HyperTableColumn(label: Text('Seats'), numeric: true),
      HyperTableColumn(label: Text('A longer name'), numeric: true),
      HyperTableColumn(label: Text('Total'), numeric: true),
    ],
    rows: [
      [Text('Studio'), Text('4'), Text('24'), Text('28')],
      [Text('Workshop'), Text('12'), Text('60'), Text('72')],
    ],
  );
  ScrollPosition place(WidgetTester tester) => tester
      .state<ScrollableState>(
        find
            .ancestor(of: find.byType(Table), matching: find.byType(Scrollable))
            .first,
      )
      .position;

  testWidgets('a table that fits is as wide as its place', (tester) async {
    Future<void> at(double width) =>
        show(tester, table, width: width, size: const Size(800, 874));
    await at(100);
    expect(place(tester).maxScrollExtent, greaterThan(0));
    final needs =
        tester.getSize(find.byType(Table)).width +
        // What is round the table.
        100 -
        place(tester).viewportDimension;
    for (final spare in [4.0, 20.0, 60.0, 90.0]) {
      await at(needs + spare);
      expect(place(tester).maxScrollExtent, 0, reason: '$spare to spare');
      final column = tester.getRect(find.text('A longer name'));
      final total = tester.getRect(find.text('Total'));
      expect(total.left, greaterThan(column.right));
    }
  });
}
