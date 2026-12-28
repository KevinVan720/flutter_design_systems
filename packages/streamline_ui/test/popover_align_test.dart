// What opens at the end of a page lines up with the end of what opens it.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core/ui_core.dart' show RawOverlayAnchor, RawPopoverAlign;

void main() {
  for (final align in [RawPopoverAlign.start, RawPopoverAlign.end]) {
    for (final (name, opens) in _parts) {
      testWidgets('$name opens on the ${align.name} of its button', (
        tester,
      ) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(1440, 900);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          StreamlineApp(home: Center(child: opens(align))),
        );
        final button = tester.getRect(find.byKey(_button));
        await tester.tap(find.byKey(_button));
        await tester.pumpAndSettle();
        final words = tester.getRect(find.text('A choice of some words'));
        // The words stand at the end of their panel, a little in.
        final (before, after) = (
          words.left - button.left,
          button.right - words.right,
        );
        switch (align) {
          case RawPopoverAlign.end:
            expect(after, inInclusiveRange(0, 80));
            expect(before, isNegative);
          case _:
            expect(before, isNonNegative);
            expect(after, isNegative);
        }
      });
    }
  }
}

const _button = ValueKey('button');

Widget _opener(RawOverlayAnchor anchor) => GestureDetector(
  key: _button,
  behavior: HitTestBehavior.opaque,
  onTap: anchor.toggle,
  child: const SizedBox(width: 60, height: 40),
);

final List<(String, Widget Function(RawPopoverAlign align))> _parts = [
  (
    'a popover',
    (align) => StreamlinePopover(
      align: align,
      builder: (context, anchor) => _opener(anchor),
      content: (context, close) => const SizedBox(
        width: 280,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          widthFactor: 1,
          child: Text('A choice of some words'),
        ),
      ),
    ),
  ),
  (
    'a menu',
    (align) => StreamlineMenu(
      align: align,
      builder: (context, anchor) => _opener(anchor),
      entries: [
        StreamlineMenuEntry(label: 'A choice of some words', onPressed: () {}),
      ],
    ),
  ),
];
