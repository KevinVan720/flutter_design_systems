// A key at the end of a page opens its menu over the page: it can end where the
// key does.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a menu lines up with its key in ${direction.name}', (
      tester,
    ) async {
      late BuildContext page;
      await tester.pumpWidget(
        NeumorphicApp(
          home: Directionality(
            textDirection: direction,
            child: Builder(
              builder: (context) {
                page = context;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      const key = Rect.fromLTWH(360, 200, 80, 40);
      Future<Rect> open(RawPopoverAlign align) async {
        final closed = showNeumorphicMenu<int>(
          page,
          anchor: key,
          align: align,
          items: const [NeumorphicMenuItem(0, label: Text('Mark as read'))],
        );
        await tester.pumpAndSettle();
        final menu = tester.getRect(find.byType(NeumorphicMenu<int>));
        await tester.tapAt(const Offset(4, 4));
        await tester.pumpAndSettle();
        expect(await closed, isNull);
        return menu;
      }

      final start = await open(RawPopoverAlign.start);
      final end = await open(RawPopoverAlign.end);
      final ltr = direction == TextDirection.ltr;
      expect(ltr ? start.left : start.right, ltr ? key.left : key.right);
      expect(ltr ? end.right : end.left, ltr ? key.right : key.left);
    });
  }
}
