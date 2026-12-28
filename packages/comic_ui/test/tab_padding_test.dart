import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// A tab bar scrolls only when its tabs need more than the row, and they need
// what they are drawn with: an app's own padding, not Comic's.
void main() {
  setUpAll(comicLoadFonts);

  testWidgets('tabs with a padding of their own share a phone', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 800);
    addTearDown(tester.view.reset);
    Future<Rect> last(ComicStyle? style) async {
      await tester.pumpWidget(
        ComicApp(
          key: UniqueKey(),
          home: ComicScaffold(
            body: ComicTabBar(
              style: style,
              tabs: const ['To do', 'In work', 'Needs you', 'Done'],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getRect(find.text('Done'));
    }

    Finder scroller() => find.descendant(
      of: find.byType(ComicTabBar),
      matching: find.byType(Scrollable),
    );
    await last(null);
    expect(scroller(), findsOne, reason: "with Comic's padding they scroll");
    final done = await last(
      const ComicStyle(
        textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 14)),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 4)),
      ),
    );
    expect(scroller(), findsNothing);
    final bar = tester.getRect(find.byType(ComicTabBar));
    // One width each: the last tab's words are in the middle of its quarter.
    expect(done.center.dx, closeTo(bar.right - bar.width / 8, 2));
  });

  testWidgets('on a narrow phone names of unlike width share the row', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    const names = ['To do', 'In work', 'Needs you', 'Done'];
    await tester.pumpWidget(
      const ComicApp(
        home: ComicScaffold(
          body: ComicTabBar(
            style: ComicStyle(
              textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 14)),
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 4),
              ),
            ),
            tabs: names,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byType(ComicTabBar));
    final words = [for (final name in names) tester.getRect(find.text(name))];
    final before = words.first.left - bar.left;
    expect(bar.right - words.last.right, closeTo(before, 2));
    for (var i = 1; i < words.length; i++) {
      expect(words[i].left - words[i - 1].right, closeTo(2 * before, 6));
    }
  });
}
