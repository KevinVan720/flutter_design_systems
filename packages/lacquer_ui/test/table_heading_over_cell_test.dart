// A data table's headings stand over what they head: the box over the rows' boxes, a name over its cells.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

void main() {
  for (final selectable in [true, false]) {
    testWidgets('headings stand over their cells, selectable: $selectable', (
      tester,
    ) async {
      final table = LacquerTableController<String>(
        rows: const ['Ink', 'Paper'],
        rowKey: (r) => r,
        columns: const [LacquerDataColumn(id: 'item', label: 'Item')],
      );
      addTearDown(table.dispose);
      await tester.pumpWidget(
        LacquerApp(
          home: Center(
            child: SizedBox(
              width: 480,
              child: LacquerDataTable<String>(
                controller: table,
                selectable: selectable,
                cellBuilder: (context, r, column) => Text(r),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('ITEM')).dx,
        moreOrLessEquals(tester.getTopLeft(find.text('Ink')).dx),
      );
      if (!selectable) return;
      final boxes = find.byType(LacquerCheckIndicator);
      expect(
        tester.getCenter(boxes.first).dx,
        moreOrLessEquals(tester.getCenter(boxes.at(1)).dx),
      );
    });
  }
}
