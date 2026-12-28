// A popover lines up with the start of its key, or with its end.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    for (final alignEnd in [false, true]) {
      testWidgets(
        'a popover ${alignEnd ? 'ends' : 'begins'} where its key does, '
        '${direction.name}',
        (tester) async {
          const key = ValueKey('key'), held = ValueKey('held');
          await tester.pumpWidget(
            SketchApp(
              home: Directionality(
                textDirection: direction,
                child: Center(
                  child: SketchPopover(
                    alignEnd: alignEnd,
                    width: 200,
                    style: const SketchStyle(
                      padding: WidgetStatePropertyAll(EdgeInsets.zero),
                    ),
                    builder: (context, toggle, open) => SketchButton(
                      key: key,
                      onPressed: toggle,
                      child: const Text('Filters'),
                    ),
                    content: (context, close) =>
                        const SizedBox(key: held, width: 200, height: 40),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.byKey(key));
          await tester.pumpAndSettle();
          final at = tester.getRect(find.byKey(key));
          final sheet = tester.getRect(find.byKey(held));
          final right = alignEnd == (direction == TextDirection.ltr);
          expect(
            right ? sheet.right : sheet.left,
            moreOrLessEquals(right ? at.right : at.left, epsilon: 3),
          );
        },
      );
    }
  }
}
