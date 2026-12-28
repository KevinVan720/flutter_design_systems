import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

import 'support.dart';

void main() {
  const action = WeIconButton(
    icon: WeIcon(WeIcons.search),
    semanticLabel: 'Search',
    onPressed: _none,
  );

  for (final (name, bar) in <(String, Widget)>[
    ('a bar', const WeAppBar(title: Text('Tasks'), actions: [action])),
    (
      'a bar over a page that scrolls',
      const CustomScrollView(
        slivers: [
          WeSliverAppBar(title: 'Tasks', actions: [action]),
        ],
      ),
    ),
  ]) {
    testWidgets(
      '$name has its title and its buttons on one line on a desktop',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(900, 600);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          WeApp(
            home: Align(alignment: Alignment.topCenter, child: bar),
          ),
        );
        final button = tester.getRect(find.byType(WeIconButton));
        expect(
          tester.getRect(find.text('Tasks')).center.dy,
          moreOrLessEquals(button.center.dy, epsilon: 1),
        );
      },
    );
  }

  testWidgets('a large title stands under its bar on a phone, and in it once '
      'the page has scrolled', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const WeApp(
        home: CustomScrollView(
          slivers: [
            WeSliverAppBar(title: 'Tasks', largeTitle: true, actions: [action]),
            SliverToBoxAdapter(child: SizedBox(height: 2000)),
          ],
        ),
      ),
    );
    final button = tester.getRect(find.byType(WeIcon));
    // The bar holds the name too, unseen until the large one has gone.
    final large = find.text('Tasks').first;
    final small = find.text('Tasks').last;
    double shown() => tester
        .widget<AnimatedOpacity>(
          find.ancestor(of: small, matching: find.byType(AnimatedOpacity)),
        )
        .opacity;
    expect(tester.getRect(large).top, greaterThan(button.bottom));
    expect(shown(), 0);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(shown(), 1);
    expect(
      tester.getRect(small).center.dy,
      moreOrLessEquals(button.center.dy, epsilon: 1),
    );
  });

  testWidgets('Tab and Shift+Tab reach a button in the bar without moving the '
      'page', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    final page = ScrollController();
    addTearDown(page.dispose);
    await tester.pumpWidget(
      WeApp(
        home: CustomScrollView(
          controller: page,
          slivers: [
            const WeSliverAppBar(title: 'Tasks', actions: [action]),
            SliverPadding(
              padding: const EdgeInsets.only(top: 40, bottom: 2000),
              sliver: SliverToBoxAdapter(
                child: WeButton(onPressed: () {}, child: const Text('First')),
              ),
            ),
          ],
        ),
      ),
    );
    bool inBar() => Focus.of(tester.element(find.byType(WeIcon))).hasFocus;
    bool inPage() => Focus.of(tester.element(find.text('First'))).hasFocus;
    for (final from in [0.0, 20.0]) {
      page.jumpTo(from);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      if (!inBar()) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
      }
      expect(inBar(), isTrue);
      expect(page.offset, from);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(inPage(), isTrue);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(inBar(), isTrue);
      expect(page.offset, from);
    }
  });

  testWidgets('Shift+Tab goes back the way Tab came where the page has gone '
      'under its bar', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WeApp(
        home: Column(
          children: [
            const WeButton(onPressed: _none, child: Text('Over it')),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  const WeSliverAppBar(title: 'Tasks', actions: [action]),
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        for (var i = 0; i < 30; i++)
                          WeButton(onPressed: () {}, child: Text('Row $i')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    String here() {
      final at = FocusManager.instance.primaryFocus!.context!;
      final words = find.descendant(
        of: find.byElementPredicate((e) => e == at),
        matching: find.byType(Text),
      );
      return words.evaluate().isEmpty
          ? 'Search'
          : (words.evaluate().first.widget as Text).data!;
    }

    final there = <String>[];
    for (var i = 0; i < 25; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      there.add(here());
    }
    expect(there.take(4), ['Over it', 'Search', 'Row 0', 'Row 1']);
    // The first rows are over the window's top now.
    expect(tester.getRect(find.text('Row 0')).bottom, lessThan(0));
    final back = <String>[here()];
    for (var i = 1; i < 25; i++) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      back.add(here());
    }
    expect(back.reversed, there);
  });

  testWidgets(
    'what stands over the places is on the line of the page\'s name',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1280, 800);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WeApp(
          home: Builder(
            builder: (context) => WeScaffold(
              destinations: const [
                WeDestination(icon: WeIcon(WeIcons.home), label: 'Today'),
                WeDestination(icon: WeIcon(WeIcons.done), label: 'Projects'),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              header: Text(
                'Studio',
                style: WeTheme.of(context).textTheme.title,
              ),
              body: const CustomScrollView(
                slivers: [
                  WeSliverAppBar(title: 'Tasks', actions: [action]),
                ],
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getRect(find.text('Studio')).center.dy,
        moreOrLessEquals(
          tester.getRect(find.text('Tasks')).center.dy,
          epsilon: 1,
        ),
      );
    },
  );

  testWidgets('a command shows its keys on a tablet, not on a phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (width, shown) in [(1280.0, 1), (402.0, 0)]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pumpWidget(
        const WeApp(
          home: Center(
            child: WeCommandPalette(
              commands: [
                WeCommand(label: 'Save', shortcut: 'Ctrl S', onPressed: _none),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Ctrl S'), findsNWidgets(shown));
    }
  });

  testWidgets(
    'a button in the bar answers while the list still glides, and a '
    'row only stops it',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      final pressed = <String>[];
      await tester.pumpWidget(
        WeApp(
          home: CustomScrollView(
            slivers: [
              WeSliverAppBar(
                title: 'Tasks',
                actions: [
                  WeIconButton(
                    icon: const WeIcon(WeIcons.search),
                    semanticLabel: 'Search',
                    onPressed: () => pressed.add('search'),
                  ),
                ],
              ),
              WeSliverListGroup(
                itemCount: 200,
                itemBuilder: (_, i) => WeListTile(
                  title: Text('Row $i'),
                  onTap: () => pressed.add('row'),
                ),
              ),
            ],
          ),
        ),
      );
      final list = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      Future<void> swipe() async {
        await tester.fling(
          find.byType(CustomScrollView),
          const Offset(0, -300),
          2500,
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(list.isScrollingNotifier.value, isTrue);
      }

      await swipe();
      await tester.tap(find.byType(WeIconButton));
      expect(pressed, ['search']);
      await tester.pumpAndSettle();

      await swipe();
      await tester.tapAt(const Offset(200, 500));
      final stopped = list.pixels;
      await tester.pumpAndSettle();
      expect(pressed, ['search']);
      expect(list.pixels, moreOrLessEquals(stopped, epsilon: 1));

      await tester.tapAt(const Offset(200, 500));
      await tester.pumpAndSettle();
      expect(pressed, ['search', 'row']);
      await tester.pumpWidget(const SizedBox());
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  for (final theme in [WeThemeData.light(), WeThemeData.dark()]) {
    testWidgets('the open place is green and the others are ink, '
        '${theme.colors.brightness.name}', (tester) async {
      await show(
        tester,
        WeNavigationBar(
          destinations: const [
            WeDestination(label: 'Today', icon: WeIcon(WeIcons.home)),
            WeDestination(label: 'Tasks', icon: WeIcon(WeIcons.done)),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
        theme: theme,
      );
      Color inkOf(String place) =>
          tester.widget<Text>(find.text(place)).style!.color!;
      expect(inkOf('Today'), theme.colors.accent);
      expect(inkOf('Tasks'), isNot(theme.colors.accent));
    });
  }

  testWidgets('a name in large text stands clear of the arrow back', (
    tester,
  ) async {
    await tester.pumpWidget(
      WeApp(
        debugShowCheckedModeBanner: false,
        theme: WeThemeData.light(),
        builder: (context, page) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 2,
          maxScaleFactor: 2,
          child: page!,
        ),
        home: Column(
          children: [
            WeAppBar(
              leading: WeIconButton(
                icon: const WeIcon(WeIcons.back),
                semanticLabel: 'Back',
                onPressed: () {},
              ),
              title: const Text('Ajustes'),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final arrow = tester.getRect(find.byType(WeIcon));
    expect(
      tester.getRect(find.text('Ajustes')).left - arrow.right,
      greaterThanOrEqualTo(8),
    );
  });

  testWidgets('the bar at the foot leaves the window without fading', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget app({required bool shown}) => WeApp(
      home: WeScaffold(
        destinations: const [
          WeDestination(label: 'Today', icon: SizedBox()),
          WeDestination(label: 'Tasks', icon: SizedBox()),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        showNavigation: shown,
        body: const SizedBox.expand(),
      ),
    );
    final bar = find.text('Today');
    await tester.pumpWidget(app(shown: true));
    expect(tester.getBottomLeft(bar).dy, lessThan(874));
    await tester.pumpWidget(app(shown: false));
    await tester.pump(const Duration(milliseconds: 100));
    final fade = find.ancestor(of: bar, matching: find.byType(FadeTransition));
    for (final element in fade.evaluate()) {
      expect((element.widget as FadeTransition).opacity.value, 1);
    }
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(bar).dy, greaterThanOrEqualTo(874));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a place with a badge says what it counts', (tester) async {
    for (final width in [402.0, 1000.0]) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 800);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WeApp(
          home: WeScaffold(
            destinations: const [
              WeDestination(
                icon: WeIcon(WeIcons.home),
                label: 'Today',
                badge: '3',
                badgeLabel: '3 questions',
              ),
              WeDestination(
                icon: WeIcon(WeIcons.time),
                label: 'Time',
                badge: '2',
              ),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            body: Column(
              children: [
                WeTabBar(
                  tabs: const [
                    WeTab(label: 'Details'),
                    WeTab(
                      label: 'Comments',
                      badge: '5',
                      badgeLabel: '5 unread',
                    ),
                  ],
                  selectedIndex: 0,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.semantics.byLabel(RegExp('Today, 3 questions')), findsOne);
      expect(find.semantics.byLabel(RegExp('Time, 2')), findsOne);
      expect(find.semantics.byLabel(RegExp('Comments\n5 unread')), findsOne);
    }
  });

  testWidgets('the page beside the places begins on a whole pixel', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1000, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WeApp(
        home: WeScaffold(
          destinations: const [
            WeDestination(icon: WeIcon(WeIcons.home), label: 'Today'),
            WeDestination(icon: WeIcon(WeIcons.time), label: 'Time'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const SizedBox.expand(key: Key('page')),
        ),
      ),
    );
    expect(tester.getRect(find.byKey(const Key('page'))).left, 60);
  });
}

void _none() {}
