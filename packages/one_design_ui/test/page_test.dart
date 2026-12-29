// A page's content: as wide as it is easy to read, in the middle of the room.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

void main() {
  Future<void> open(WidgetTester tester, double width, Widget page) async {
    tester.view
      ..physicalSize = Size(width, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      OneApp(debugShowCheckedModeBanner: false, home: page),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Widget page({double? maxWidth, EdgeInsets? padding}) {
    final bar = OneSliverAppBar(
      title: const Text('Tasks'),
      isLarge: false,
      actions: [
        OneIconButton.plain(
          icon: const OneIcon(OneIcons.more),
          semanticLabel: 'More',
          onPressed: () {},
        ),
      ],
    );
    const slivers = [
      SliverToBoxAdapter(
        child: OneListGroup(children: [OneListTile(title: Text('Row'))]),
      ),
    ];
    return maxWidth == null
        ? OneScreen(appBar: bar, padding: padding, slivers: slivers)
        : OneScreen(
            appBar: bar,
            maxWidth: maxWidth,
            padding: padding,
            slivers: slivers,
          );
  }

  for (final width in [402.0, 820.0, 1440.0, 1920.0, 2560.0]) {
    testWidgets('at ${width.round()}', (tester) async {
      final margin = width < 760 ? 10.0 : 20.0;
      for (final most in [null, OneScreen.forms, 900.0, double.infinity]) {
        await open(tester, width, page(maxWidth: most));
        final group = tester.getRect(find.byType(OneListGroup));
        final whole = width - 2 * margin;
        final wide = most ?? OneScreen.cards;
        expect(group.width, closeTo(wide < whole ? wide : whole, 0.5));
        expect(group.center.dx, closeTo(width / 2, 0.5));
        final button = tester.getRect(find.byType(OneIconButton));
        if (wide + 40 < width) expect(button.right, closeTo(group.right, 8));
        // The bar is over the content, not beside it.
        expect(button.bottom, lessThanOrEqualTo(group.top));
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a room of its own', (tester) async {
    await open(tester, 402, page(padding: const EdgeInsets.all(30)));
    expect(tester.getRect(find.byType(OneListGroup)).left, 30);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Tab goes through the bar at the top, then through the page', (
    tester,
  ) async {
    await open(
      tester,
      402,
      OneScreen(
        appBar: OneSliverAppBar(
          title: const Text('Tasks'),
          isLarge: false,
          actions: [
            for (final (icon, name) in [
              (OneIcons.search, 'Search'),
              (OneIcons.more, 'More'),
            ])
              OneIconButton.plain(
                icon: OneIcon(icon),
                semanticLabel: name,
                onPressed: () {},
              ),
          ],
        ),
        slivers: [
          SliverList.list(
            children: [
              for (var i = 1; i <= 30; i++)
                OneButton(onPressed: () {}, child: Text('Row $i')),
            ],
          ),
        ],
      ),
    );
    // What has the focus: a row by its words, a button of the bar by its name.
    Future<String> tab({bool back = false}) async {
      if (back) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      if (back) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      final at = FocusManager.instance.primaryFocus!.context! as Element;
      final button = at.findAncestorWidgetOfExactType<OneIconButton>();
      if (button != null) return button.semanticLabel;
      final row = at.findAncestorWidgetOfExactType<OneButton>()!;
      return (row.child as Text).data!;
    }

    final rows = [for (var i = 1; i <= 25; i++) 'Row $i'];
    expect(
      [for (var i = 0; i < 27; i++) await tab()],
      ['Search', 'More', ...rows],
    );
    // Rows have gone up behind the bar, and none of them is lost there.
    expect(
      [for (var i = 0; i < 26; i++) await tab(back: true)],
      [...rows.reversed.skip(1), 'More', 'Search'],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the large name is no wider than the page', (tester) async {
    await open(
      tester,
      1920,
      const OneScreen(
        appBar: OneSliverAppBar(
          title: Text('Tasks'),
          largeTitle: Text('Thirty open tasks'),
          isLarge: true,
        ),
        maxWidth: OneScreen.forms,
        slivers: [SliverToBoxAdapter(child: SizedBox(height: 40))],
      ),
    );
    final name = tester.getRect(find.text('Thirty open tasks'));
    expect(name.width, lessThanOrEqualTo(OneScreen.forms));
    expect(name.center.dx, 960);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'a page that comes back scrolled has its bar from its first frame '
    'as it stays',
    (tester) async {
      tester.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final down in [120.0, 270.0, 320.0, 700.0]) {
        final scroll = ScrollController(initialScrollOffset: down);
        await tester.pumpWidget(
          OneApp(
            key: UniqueKey(),
            debugShowCheckedModeBanner: false,
            home: OneScreen(
              controller: scroll,
              appBar: OneSliverAppBar(
                title: const Text('Tasks'),
                subtitle: const Text('4 left'),
                actions: [
                  OneIconButton.plain(
                    icon: const OneIcon(OneIcons.more),
                    semanticLabel: 'More',
                    onPressed: () {},
                  ),
                ],
              ),
              slivers: [
                for (var i = 0; i < 30; i++)
                  SliverToBoxAdapter(
                    child: SizedBox(height: 60, child: Text('Row $i')),
                  ),
              ],
            ),
          ),
        );
        final page = find.byType(OneScreen);
        final first = await tester.runAsync(
          () => captureImage(tester.element(page)),
        );
        // The bar's own time, and not yet that of a page let go of half way.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(scroll.offset, down);
        await expectLater(page, matchesReferenceImage(first!), reason: '$down');
        first.dispose();
        await tester.pumpWidget(const SizedBox());
        scroll.dispose();
      }
    },
  );
}
