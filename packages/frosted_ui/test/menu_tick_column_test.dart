// A menu keeps a column for its ticks only where one of its items is ticked or
// has a colour's dot, and one for its signs only where one has a sign: the
// words of all rows start at one edge, without an empty column before them.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    // How far in the words of each item start.
    Future<List<double>> starts(
      WidgetTester tester,
      List<FrostedMenuItem<int>> items,
    ) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        FrostedApp(
          home: Directionality(
            textDirection: direction,
            child: Center(
              child: FrostedMenu<int>(items: items, onSelected: (_) {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final menu = tester.getRect(find.byType(FrostedMenu<int>));
      return [
        for (final item in items)
          if (tester.getRect(find.text((item.label as Text).data!))
              case final words)
            direction == TextDirection.ltr
                ? words.left - menu.left
                : menu.right - words.right,
      ];
    }

    testWidgets('a menu of plain words keeps no column, ${direction.name}', (
      tester,
    ) async {
      final plain = await starts(tester, const [
        FrostedMenuItem(0, Text('Pause')),
        FrostedMenuItem(1, Text('Hide')),
      ]);
      expect(plain, everyElement(16));
    });

    testWidgets('one tick or one sign keeps it, ${direction.name}', (
      tester,
    ) async {
      final ticked = await starts(tester, const [
        FrostedMenuItem(0, Text('Pause'), checked: true),
        FrostedMenuItem(1, Text('Hide')),
      ]);
      expect(ticked, everyElement(greaterThan(32)));
      expect(ticked.toSet(), hasLength(1));

      final signs = await starts(tester, const [
        FrostedMenuItem(0, Text('Pause'), leading: Icon(IconData(0xe000))),
        FrostedMenuItem(1, Text('Hide')),
      ]);
      expect(signs, ticked);
    });
  }
}
