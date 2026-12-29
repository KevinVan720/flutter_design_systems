// A data table's headings stand over what they head: the box over the rows' boxes, a name over its cells.
import 'package:clay_ui/clay_parts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final selectable in [true, false]) {
    testWidgets('headings stand over their cells, selectable: $selectable', (
      tester,
    ) async {
      final table = ClayTableController<String>(
        rows: const ['Ink', 'Paper'],
        rowKey: (r) => r,
        columns: const [ClayDataColumn(id: 'item', label: 'Item')],
      );
      addTearDown(table.dispose);
      await tester.pumpWidget(
        ClayApp(
          home: Center(
            child: SizedBox(
              width: 480,
              child: ClayDataTable<String>(
                controller: table,
                selectable: selectable,
                cell: (r, column) => r,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Item')).dx,
        moreOrLessEquals(tester.getTopLeft(find.text('Ink')).dx),
      );
      if (!selectable) return;
      final boxes = find.byType(ClayCheckMark);
      expect(
        tester.getCenter(boxes.first).dx,
        moreOrLessEquals(tester.getCenter(boxes.at(1)).dx),
      );
      // Its plate under the pointer stands in from the slab, as a row's does.
      final plate = find.ancestor(
        of: boxes.first,
        matching: find.byType(AnimatedClaySurface),
      );
      expect(
        tester.getTopLeft(plate.first).dx -
            tester.getTopLeft(find.byType(ClayDataTable<String>)).dx,
        greaterThanOrEqualTo(4),
      );
    });
  }
}
