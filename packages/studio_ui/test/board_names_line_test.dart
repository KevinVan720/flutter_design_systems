import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_parts.dart';

/// A column's name stands over the words of its cards.
void main() {
  for (final direction in TextDirection.values) {
    testWidgets('one line, ${direction.name}', (tester) async {
      await tester.pumpWidget(
        StudioApp(
          debugShowCheckedModeBanner: false,
          home: Directionality(
            textDirection: direction,
            child: StudioBoard<String>(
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
      expect(from, closeTo(0, .6));
    });
  }
}
