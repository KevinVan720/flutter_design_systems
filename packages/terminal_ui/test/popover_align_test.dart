// What a button at the end of a page opens ends where the button does, right to
// left too: its start edge would take it past the page's.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart' show RawOverlayAnchor;

void main() {
  for (final (name, direction) in [
    for (final name in ['popover', 'menu'])
      for (final direction in TextDirection.values) (name, direction),
  ]) {
    testWidgets('a $name ends where its button does, ${direction.name}', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1600, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const button = Key('button'), words = Key('words');
      Widget opens(BuildContext context, RawOverlayAnchor anchor) => TermButton(
        key: button,
        label: const Text('filters'),
        onPressed: anchor.toggle,
      );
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
                    child: name == 'menu'
                        ? TermMenu(
                            align: RawPopoverAlign.end,
                            cols: 50,
                            anchorBuilder: opens,
                            items: const [
                              TermMenuItem(
                                label: SizedBox(key: words, width: 300),
                                onPressed: null,
                              ),
                            ],
                          )
                        : TermPopover(
                            align: RawPopoverAlign.end,
                            cols: 50,
                            anchorBuilder: opens,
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
