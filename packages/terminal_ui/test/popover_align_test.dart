// A popover whose button stands at the end of a page ends where the button does,
// right to left too: its start edge would take it past the page's.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a popover ends where its button does, ${direction.name}', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1600, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const button = Key('button'), words = Key('words');
      await tester.pumpWidget(
        TermApp(
          debugShowCheckedModeBanner: false,
          home: Directionality(
            textDirection: direction,
            child: Builder(
              builder: (context) => ColoredBox(
                color: TermTheme.of(context).background,
                child: Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: Padding(
                    padding: const EdgeInsets.all(200),
                    child: TermPopover(
                      align: RawPopoverAlign.end,
                      cols: 50,
                      anchorBuilder: (context, anchor) => TermButton(
                        key: button,
                        label: const Text('filters'),
                        onPressed: anchor.toggle,
                      ),
                      builder: (context) => const SizedBox(
                        key: words,
                        width: double.infinity,
                        height: 80,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(button));
      await tester.pumpAndSettle();
      final key = tester.getRect(find.byKey(button));
      final card = tester.getRect(find.byKey(words));
      final (over, short) = direction == TextDirection.ltr
          ? (card.right - key.right, key.left - card.left)
          : (key.left - card.left, card.right - key.right);
      expect(over, lessThanOrEqualTo(0));
      expect(short, greaterThan(100), reason: 'it goes on from its button');
    });
  }
}
