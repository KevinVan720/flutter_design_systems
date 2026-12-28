// A menu and a popover line up with the start of their key, or with its end.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final direction in TextDirection.values) {
    for (final align in [RawPopoverAlign.start, RawPopoverAlign.end]) {
      testWidgets('they keep to the ${align.name} of their key, '
          '${direction.name}', (tester) async {
        const menu = ValueKey('menu'), popover = ValueKey('popover');
        Widget button(Key key, RawOverlayAnchor anchor) => PixelButton(
          key: key,
          onPressed: anchor.toggle,
          child: const Text('More'),
        );
        await tester.pumpWidget(
          PixelApp(
            home: Directionality(
              textDirection: direction,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PixelMenu(
                      align: align,
                      entries: [
                        PixelMenuEntry(
                          label: 'Everything of this project',
                          onPressed: () {},
                        ),
                      ],
                      builder: (context, anchor) => button(menu, anchor),
                    ),
                    PixelPopover(
                      align: align,
                      builder: (context, anchor) => button(popover, anchor),
                      content: (context, close) => const Text('Held'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        final right =
            (align == RawPopoverAlign.end) == (direction == TextDirection.ltr);
        for (final (key, type) in [
          (menu, PixelMenuWindow),
          (popover, PixelPopoverWindow),
        ]) {
          await tester.tap(find.byKey(key));
          await tester.pumpAndSettle();
          final at = tester.getRect(find.byKey(key));
          final sheet = tester.getRect(find.byType(type));
          expect(
            right ? sheet.right : sheet.left,
            moreOrLessEquals(right ? at.right : at.left, epsilon: 3),
            reason: '$type',
          );
          await tester.tapAt(const Offset(4, 4));
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
