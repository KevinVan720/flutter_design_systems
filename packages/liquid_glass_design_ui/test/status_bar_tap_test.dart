import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A tap on an iPhone's status bar takes the list in front to its top. On an iPad it opens the menus of the app, and no list moves.
void main() {
  // As the engine tells it.
  Future<void> tapStatusBar(WidgetTester t) async {
    await t.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.statusBar.name,
      SystemChannels.statusBar.codec.encodeMethodCall(
        const MethodCall('handleScrollToTop'),
      ),
      (_) {},
    );
    await t.pumpAndSettle();
  }

  void phone(WidgetTester t) {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(t.view.reset);
  }

  List<Widget> rows(String name) => [
    for (var i = 0; i < 60; i++) SizedBox(height: 50, child: Text('$name $i')),
  ];
  // Where the list that holds rows of [name] is.
  ScrollPosition at(WidgetTester t, String name) =>
      Scrollable.of(t.element(find.textContaining('$name ').first)).position;

  final iPhone = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets("a page's list goes to its top", (t) async {
    phone(t);
    await t.pumpWidget(GlassApp(home: ListView(children: rows('Row'))));
    at(t, 'Row').jumpTo(900);
    await t.pump();
    await tapStatusBar(t);
    expect(at(t, 'Row').pixels, 0);
  }, variant: iPhone);

  for (final large in [false, true]) {
    testWidgets(
      'so does the one under a bar${large ? ' with a large title' : ''}, by its own controller',
      (t) async {
        phone(t);
        final list = ScrollController();
        addTearDown(list.dispose);
        await t.pumpWidget(
          GlassApp(
            home: GlassBarRoom(
              bar: GlassNavigationBar(
                title: const Text('Walks'),
                large: large,
                controller: list,
              ),
              builder: (context, top) => ListView(
                controller: list,
                padding: EdgeInsets.only(top: top),
                children: rows('Row'),
              ),
            ),
          ),
        );
        list.jumpTo(900);
        await t.pumpAndSettle();
        await tapStatusBar(t);
        expect(list.offset, 0);
        // The large title stands under the buttons again.
        if (large) {
          expect([
            for (final it in find.text('Walks').evaluate())
              (it.renderObject! as RenderBox).localToGlobal(Offset.zero).dy,
          ], contains(greaterThan(100)));
        }
      },
      variant: iPhone,
    );
  }

  testWidgets(
    'under a sheet the page stays where it is, and the list on the sheet goes',
    (t) async {
      phone(t);
      final list = ScrollController();
      addTearDown(list.dispose);
      var open = true;
      late StateSetter set;
      await t.pumpWidget(
        GlassApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              set = setState;
              return GlassSheet(
                open: open,
                heights: const [.5, 1],
                height: 1,
                content: (context) => ListView(children: rows('Place')),
                child: Stack(
                  children: [
                    ListView(controller: list, children: rows('Row')),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: GlassNavigationBar(
                        title: const Text('Walks'),
                        controller: list,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      list.jumpTo(900);
      at(t, 'Place').jumpTo(700);
      await t.pump();
      await tapStatusBar(t);
      expect(at(t, 'Place').pixels, 0);
      expect(list.offset, 900);
      set(() => open = false);
      await t.pumpAndSettle();
      await tapStatusBar(t);
      expect(list.offset, 0);
    },
    variant: iPhone,
  );

  testWidgets('a page under another stays where it is', (t) async {
    phone(t);
    final keys = GlobalKey<NavigatorState>();
    await t.pumpWidget(
      GlassApp(
        navigatorKey: keys,
        home: ListView(children: rows('Row')),
      ),
    );
    at(t, 'Row').jumpTo(900);
    final under = at(t, 'Row');
    keys.currentState!.push(
      GlassPageRoute<void>(builder: (_) => ListView(children: rows('Place'))),
    );
    await t.pumpAndSettle();
    at(t, 'Place').jumpTo(700);
    await t.pump();
    await tapStatusBar(t);
    expect(at(t, 'Place').pixels, 0);
    expect(under.pixels, 900);
  }, variant: iPhone);

  testWidgets("a menu's rows over the bar don't hang on the page's list", (
    t,
  ) async {
    phone(t);
    final list = ScrollController();
    addTearDown(list.dispose);
    await t.pumpWidget(
      GlassApp(
        home: Stack(
          children: [
            ListView(controller: list, children: rows('Row')),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: GlassNavigationBar(
                title: const Text('Walks'),
                controller: list,
                trailing: [
                  GlassButtonGroup(
                    items: [
                      GlassBarItem.menu(
                        icon: const SizedBox.square(dimension: 20),
                        semanticLabel: 'More',
                        menu: [
                          for (var i = 0; i < 40; i++)
                            GlassMenuItem(label: 'Way $i', onPressed: () {}),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    // The first page of an app has its glass a moment later.
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('More'));
    await t.pumpAndSettle();
    expect(list.positions, hasLength(1));
    expect(find.text('Way 0'), findsOneWidget);
  }, variant: iPhone);
}
