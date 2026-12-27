// A column of numbers stands at its end, heading and figures alike.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart'
    show RawDataColumn, RawDataTableController;

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a column of numbers stands at its end: ${direction.name}', (
      tester,
    ) async {
      final controller = RawDataTableController<String>(
        rows: const ['Front window'],
        rowKey: (row) => row,
        columns: const [
          RawDataColumn(id: 'name', label: 'Name'),
          RawDataColumn(id: 'cost', label: 'Cost', numeric: true),
        ],
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        CyberdeckApp(
          theme: CyberdeckThemeData.light(),
          home: Directionality(
            textDirection: direction,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 600,
                child: CyberdeckDataTable<String>(
                  controller: controller,
                  cellBuilder: (context, row, column) =>
                      Text(column.id == 'cost' ? r'$610' : row),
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
