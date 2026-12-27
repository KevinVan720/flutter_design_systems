// A column of numbers stands at its end, heading and figures alike.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a column of numbers stands at its end: ${direction.name}', (
      tester,
    ) async {
      final controller = BrutalTableController<String>(
        rows: const ['Front window'],
        rowKey: (row) => row,
        columns: const [
          BrutalDataColumn(id: 'name', label: 'Name'),
          BrutalDataColumn(id: 'cost', label: 'Cost', numeric: true),
        ],
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        BrutalApp(
          theme: BrutalThemeData.light(),
          home: Directionality(
            textDirection: direction,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 600,
                child: BrutalDataTable<String>(
                  controller: controller,
                  cell: (row, column) => column == 'cost' ? r'$610' : row,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      double end(String words) {
        final box = tester.getRect(find.text(words));
        return direction == TextDirection.ltr ? 600 - box.right : box.left;
      }

      expect(end(r'$610'), lessThan(40));
      expect(end('COST'), lessThan(60));
    });
  }
}
