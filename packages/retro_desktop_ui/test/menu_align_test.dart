// A menu lines up with the start of its control, or with its end.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPopoverAlign;
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final direction in TextDirection.values) {
    for (final align in [RawPopoverAlign.start, RawPopoverAlign.end]) {
      testWidgets('a menu keeps to the ${align.name} of its control, '
          '${direction.name}', (tester) async {
        const key = ValueKey('key');
        await tester.pumpWidget(
          RetroDesktopApp(
            home: Directionality(
              textDirection: direction,
              child: Center(
                child: Builder(
                  key: key,
                  builder: (context) => RetroDesktopButton(
                    const Text('More'),
                    onPressed: () {
                      final box = context.findRenderObject()! as RenderBox;
                      showRetroDesktopMenu(
                        context,
                        anchor: box.localToGlobal(Offset.zero) & box.size,
                        align: align,
                        items: const [
                          RetroDesktopMenuItem(
                            'all',
                            'Everything of this project',
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byKey(key));
        await tester.pumpAndSettle();
        final at = tester.getRect(find.byKey(key));
        final menu = tester.getRect(find.byType(RetroDesktopMenu<String>));
        final right =
            (align == RawPopoverAlign.end) ==
            (Directionality.of(tester.element(find.byKey(key))) ==
                TextDirection.ltr);
        expect(right ? menu.right : menu.left, right ? at.right : at.left);
      });
    }
  }
}
