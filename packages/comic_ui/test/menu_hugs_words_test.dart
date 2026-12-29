// A menu is as wide as its words: two short ones stood in a panel twice as
// wide as they are. Longer words widen it, up to the width it had.
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

void main() {
  Future<void> page(WidgetTester tester, Widget app) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }

  Future<Rect> open(
    WidgetTester tester,
    List<ComicMenuItem<int>> items, {
    bool matchAnchorWidth = false,
    ComicStyle? style,
  }) async {
    late BuildContext here;
    await page(
      tester,
      ComicApp(
        home: Builder(
          builder: (context) {
            here = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    showComicMenu<int>(
      here,
      anchor: const Rect.fromLTWH(140, 100, 240, 40),
      align: RawPopoverAlign.end,
      items: items,
      matchAnchorWidth: matchAnchorWidth,
      style: style,
    ).ignore();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return tester.getRect(find.byType(ComicMenu<int>));
  }

  testWidgets('a menu is as wide as its words', (tester) async {
    final short = await open(tester, const [
      ComicMenuItem(0, 'Pause'),
      ComicMenuItem(1, 'Hide'),
    ]);
    expect(short.width, 180);
    expect(short.right, 380, reason: 'its end stays at its key');

    final longer = await open(tester, const [
      ComicMenuItem(0, 'Mute the chat'),
    ]);
    final words = tester.getRect(find.text('Mute the chat'));
    expect(longer.width, inExclusiveRange(180, 320));
    expect(longer.right - words.right, lessThan(28), reason: 'no room is left');

    final longest = await open(tester, const [
      ComicMenuItem(
        0,
        'Move this chat and everything in it to another project',
      ),
    ]);
    expect(longest.width, 320);
  });

  testWidgets('a field keeps its list as wide as it is', (tester) async {
    final list = await open(tester, const [
      ComicMenuItem(0, 'Day'),
      ComicMenuItem(1, 'Week', selected: true),
    ], matchAnchorWidth: true);
    expect(list.width, 240);
  });

  testWidgets('what an app asks for stands', (tester) async {
    final given = await open(
      tester,
      const [ComicMenuItem(0, 'Pause')],
      style: const ComicStyle(
        minimumSize: WidgetStatePropertyAll(Size(260, 0)),
      ),
    );
    expect(given.width, 260);
    // What can't be measured beforehand keeps the width a menu may have.
    final drawn = await open(tester, [
      ComicMenuItem(
        0,
        'Pause',
        labelWidget: LayoutBuilder(
          builder: (context, _) => const Text('Pause'),
        ),
      ),
    ]);
    expect(drawn.width, 320);
  });
}
