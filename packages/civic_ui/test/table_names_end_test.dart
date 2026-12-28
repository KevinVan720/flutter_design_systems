// The name over a column of figures ends where the figures do, on two lines, too.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final sortable in [false, true]) {
    for (final direction in TextDirection.values) {
      testWidgets('a long name over figures, ${sortable ? 'sortable, ' : ''}'
          '${direction.name}', (tester) async {
        final controller = RawDataTableController<int>(
          rows: const [1, 2],
          rowKey: (row) => row,
          columns: [
            const RawDataColumn(id: 'name', label: 'Name'),
            for (final id in ['a', 'b', 'c'])
              RawDataColumn(
                id: id,
                label: 'Workshop series',
                numeric: true,
                sortKey: sortable ? (row) => row : null,
              ),
          ],
        );
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          CivicApp(
            home: Directionality(
              textDirection: direction,
              child: Center(
                child: SizedBox(
                  width: 660,
                  child: CivicTable<int>(
                    controller: controller,
                    cellBuilder: (context, row, column) => Text('$row'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final name = tester.renderObject<RenderParagraph>(
          find
              .descendant(
                of: find.text('Workshop series'),
                matching: find.byType(RichText),
              )
              .first,
        );
        final lines = name.getBoxesForSelection(
          const TextSelection(baseOffset: 0, extentOffset: 15),
        );
        expect({for (final line in lines) line.top}, hasLength(2));
        for (final line in lines) {
          if (direction == TextDirection.ltr) {
            // A space at a line's end hangs over.
            expect(line.right, greaterThan(name.size.width - 1));
          } else {
            expect(line.left, lessThan(1));
          }
        }
      });
    }
  }
}
