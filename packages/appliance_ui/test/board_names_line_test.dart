import 'package:flutter_test/flutter_test.dart';
import 'package:appliance_ui/appliance_parts.dart';

/// A column's name stands over the words of its cards, its count over their
/// end.
void main() {
  for (final direction in TextDirection.values) {
    testWidgets('one line, ${direction.name}', (tester) async {
      await tester.pumpWidget(
        ApplianceApp(
          debugShowCheckedModeBanner: false,
          home: Directionality(
            textDirection: direction,
            child: ApplianceBoard<String>(
              semanticLabel: 'Tasks',
              columnWidth: 260,
              columns: const [
                RawBoardColumn(id: 'todo', label: 'To do', items: ['Map']),
              ],
              labelOf: (task) => task,
              onMove: (_) {},
              itemBuilder: (_, task) => Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(task),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final column = tester.getRect(find.text('To do'));
      final card = tester.getRect(find.text('Map'));
      final from = direction == TextDirection.ltr
          ? column.left - card.left
          : card.right - column.right;
      // The lamp stands over them, the name after it.
      expect(from, inInclusiveRange(8, 24));
      final words = tester.getRect(
        find.ancestor(of: find.text('Map'), matching: find.byType(Align)).first,
      );
      final number = tester.getRect(find.text('1'));
      expect(
        direction == TextDirection.ltr
            ? number.right - words.right
            : words.left - number.left,
        closeTo(0, .6),
      );
    });
  }
}
