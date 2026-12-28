import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    for (final (name, opens) in [
      (
        'a popover',
        (bool alignEnd) => SpectrumPopover(
          alignEnd: alignEnd,
          width: 300,
          showsArrow: false,
          builder: (context, anchor) => SpectrumButton(
            onPressed: anchor.toggle,
            child: const Text('Open'),
          ),
          content: (context, close) =>
              const SizedBox(key: Key('opened'), width: 260, height: 80),
        ),
      ),
      (
        'a menu',
        (bool alignEnd) => SpectrumMenu(
          alignEnd: alignEnd,
          entries: [
            SpectrumMenuEntry(
              label: 'A name longer than the button',
              onPressed: () {},
            ),
          ],
          builder: (context, anchor) => SpectrumButton(
            onPressed: anchor.toggle,
            child: const Text('Open'),
          ),
        ),
      ),
    ]) {
      testWidgets('$name ends where its button ends, ${direction.name}', (
        tester,
      ) async {
        Future<Rect> opened({required bool alignEnd}) async {
          await tester.pumpWidget(
            SpectrumApp(
              debugShowCheckedModeBanner: false,
              home: Directionality(
                textDirection: direction,
                child: Center(child: opens(alignEnd)),
              ),
            ),
          );
          await tester.tap(find.byType(SpectrumButton));
          await tester.pumpAndSettle();
          final inside = name == 'a menu'
              ? find.text('A name longer than the button')
              : find.byKey(const Key('opened'));
          final place = tester.getRect(inside);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          return place;
        }

        final atStart = await opened(alignEnd: false);
        final atEnd = await opened(alignEnd: true);
        final button = tester.getRect(find.byType(SpectrumButton));
        final ltr = direction == TextDirection.ltr;
        // As far as its padding inside the button's edge, on that side.
        expect(
          ltr ? button.right - atEnd.right : atEnd.left - button.left,
          inInclusiveRange(0, 24),
        );
        expect(
          ltr ? atStart.left - button.left : button.right - atStart.right,
          inInclusiveRange(0, 24),
        );
      });
    }
  }
}
