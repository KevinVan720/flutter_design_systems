// An entry that opens a submenu looks as one in a context menu: an arrow at its
// end, its words in the ink of the entries beside it. It had no arrow and stood
// as one that is switched off.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a submenu has its arrow, ${direction.name}', (tester) async {
      await tester.pumpWidget(
        Fluent2App(
          home: Directionality(
            textDirection: direction,
            child: Center(
              child: Fluent2ContextMenu(
                entries: [
                  RawMenuEntry(label: 'Copy', onPressed: () {}),
                  RawMenuEntry(
                    label: 'Move to',
                    children: [RawMenuEntry(label: 'Inbox', onPressed: () {})],
                  ),
                  const RawMenuEntry(label: 'Paste'),
                ],
                child: const SizedBox(
                  width: 200,
                  height: 80,
                  child: Text('Note'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tapAt(
        tester.getCenter(find.text('Note')),
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();

      final arrow = tester.getRect(find.byType(Icon));
      final words = tester.getRect(find.text('Move to'));
      expect(arrow.center.dy, moreOrLessEquals(words.center.dy, epsilon: 2));
      expect(
        direction == TextDirection.rtl
            ? words.left - arrow.right
            : arrow.left - words.right,
        greaterThan(0),
      );

      Color? ink(String words) => tester
          .renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(words),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style
          ?.color;
      expect(ink('Move to'), ink('Copy'));
      expect(ink('Paste'), isNot(ink('Copy')));
    });
  }
}
