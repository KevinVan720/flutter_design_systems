import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/strips.dart' show Strips;

import 'scene.dart';

// How much of the page is captured and blurred again when something on it changes.
void main() {
  SceneBinding.instance;

  Future<({int captures, int blurs})> during(
    WidgetTester t,
    Future<void> Function() act,
  ) async {
    final captures = PageLayer.captures, blurs = Strips.blurs;
    await act();
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    return (
      captures: PageLayer.captures - captures,
      blurs: Strips.blurs - blurs,
    );
  }

  testWidgets(
    'cards with nothing between them share a picture, with headings between them each has its own, and none is larger than it needs',
    (t) async {
      await ready(t);
      Widget cards({required bool headings}) => stage(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (headings) Text('Heading $i'),
              const Glass(child: SizedBox(width: 180, height: 60)),
              const SizedBox(height: 10),
            ],
          ],
        ),
      );
      Future<int> shown(Widget page) async {
        await t.pumpWidget(const SizedBox());
        final before = PageLayer.captures;
        await t.pumpWidget(page);
        await t.pumpAndSettle();
        final parts = t.layers.whereType<PageLayer>().single.captured;
        expect(parts, hasLength(4));
        for (final part in parts) {
          expect(part.height, lessThanOrEqualTo(144));
        }
        return PageLayer.captures - before;
      }

      expect(await shown(cards(headings: false)), 1);
      expect(await shown(cards(headings: true)), 4);
    },
  );

  // In a LayoutBuilder, as pages for phones and wide windows are: a widget in one that builds again has all of it painted again.
  Widget page(Widget part) => stage(
    LayoutBuilder(
      builder: (context, _) => Stack(
        children: [
          Positioned(left: 30, top: 40, child: part),
          for (final top in [200.0, 280.0])
            Positioned(
              left: 20,
              top: top,
              width: 300,
              height: 48,
              child: const Glass(child: SizedBox.expand()),
            ),
        ],
      ),
    ),
  );

  // A phone spends more on every step than on the glass itself.
  testWidgets('a blur is only made for glass that reads it', (t) async {
    await ready(t);
    final colour = ValueNotifier(const Color(0xFF335577));
    Future<int> steps(Widget part) async {
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        stage(
          Stack(
            children: [
              Positioned.fill(
                child: ValueListenableBuilder(
                  valueListenable: colour,
                  builder: (context, c, _) => ColoredBox(color: c),
                ),
              ),
              Center(child: part),
            ],
          ),
        ),
      );
      await t.pumpAndSettle();
      final before = Strips.blurs;
      colour.value = Color(colour.value.toARGB32() ^ 0x0F0F0F);
      await t.pump();
      return Strips.blurs - before;
    }

    Widget glass(
      double width,
      double height, [
      GlassKind kind = GlassKind.regular,
    ]) => Glass(
      kind: kind,
      child: SizedBox(width: width, height: height),
    );
    // Its tone and its rim's light.
    expect(await steps(glass(120, 44)), 2);
    // Its detail and its wide surroundings too.
    expect(await steps(glass(200, 120)), 4);
    expect(await steps(glass(120, 44, GlassKind.clear)), 2);
  });

  // It was a lens of its own at rest too, with a picture and a blur of the glass under it for every frame of a scroll.
  testWidgets("a tab bar's glass draws the chosen tab's mark itself", (
    t,
  ) async {
    await ready(t);
    final colour = ValueNotifier(const Color(0xFF335577));
    var index = 0;
    await t.pumpWidget(
      stage(
        Overlay.wrap(
          child: Stack(
            children: [
              Positioned.fill(
                child: ValueListenableBuilder(
                  valueListenable: colour,
                  builder: (context, c, _) => ColoredBox(color: c),
                ),
              ),
              Center(
                child: StatefulBuilder(
                  builder: (context, setState) => GlassTabBar(
                    tabs: const [
                      GlassTab(label: 'One'),
                      GlassTab(label: 'Two'),
                      GlassTab(label: 'Three'),
                      GlassTab(label: 'Four'),
                    ],
                    index: index,
                    onChanged: (i) => setState(() => index = i),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    Future<(int, int)> frame() async {
      final captures = PageLayer.captures, blurs = Strips.blurs;
      colour.value = Color(colour.value.toARGB32() ^ 0x0F0F0F);
      await t.pump(const Duration(milliseconds: 16));
      return (PageLayer.captures - captures, Strips.blurs - blurs);
    }

    await t.pumpAndSettle();
    expect(await frame(), (1, 3));
    final finger = await t.startGesture(t.getCenter(find.text('Three').first));
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect((await frame()).$1, 2, reason: 'a lens is up');
    await finger.up();
    await t.pumpAndSettle();
    expect(index, 2);
    expect(await frame(), (1, 3));
  });

  testWidgets('a press on a button leaves the rest of the page alone', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(
      page(GlassButton(onPressed: () {}, child: const Text('Save'))),
    );
    await t.pumpAndSettle();
    final done = await during(t, () async {
      final finger = await t.startGesture(t.getCenter(find.text('Save')));
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      await finger.up();
    });
    // Before each pane was painted by itself: two for each of some fifty frames.
    expect(done.captures, lessThan(6));
  });

  testWidgets('a menu that opens captures the page only where it grows', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(
      GlassApp(
        home: page(
          GlassMenuPicker<int>(
            value: 1,
            options: const [1, 2, 3],
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final done = await during(
      t,
      () => t.tap(find.byType(GlassMenuPicker<int>)),
    );
    // It grows over some forty frames. Its own place in the layers isn't a change of the page.
    expect(done.captures, lessThan(16));
  });

  // The words were built again for every step, and all the glass on the page took a new picture of it for each.
  testWidgets('bare words with a menu leave the glass elsewhere alone', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(
      GlassApp(
        home: page(
          GlassMenu.internal(
            glass: false,
            items: [
              GlassMenuItem(label: 'One', onPressed: () {}),
              GlassMenuItem(label: 'Two', onPressed: () {}),
            ],
            child: const Text('Sort'),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final opened = await during(t, () => t.tap(find.text('Sort')));
    expect(find.text('Two'), findsOneWidget);
    await t.pumpAndSettle();
    final closed = await during(t, () => t.tapAt(const Offset(430, 470)));
    await t.pumpAndSettle();
    expect(find.text('Two'), findsNothing);
    // Both take some forty frames.
    expect(opened.captures, lessThan(24), reason: 'as it opens');
    expect(closed.captures, lessThan(24), reason: 'as it closes');
  });

  testWidgets('a layer kept from the frame before is no change of the page', (
    t,
  ) async {
    await ready(t);
    final colour = ValueNotifier(const Color(0xFF335577));
    await t.pumpWidget(
      stage(
        Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: ValueListenableBuilder(
                  valueListenable: colour,
                  builder: (context, c, _) => ColoredBox(color: c),
                ),
              ),
            ),
            const Positioned(
              left: 30,
              top: 40,
              child: Glass(child: SizedBox(width: 180, height: 60)),
            ),
            const Positioned(right: 0, bottom: 0, child: _Blink()),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    final done = await during(t, () async {
      colour.value = const Color(0xFF775533);
      await t.pump();
      for (var i = 0; i < 3; i++) {
        t.state<_BlinkState>(find.byType(_Blink)).blink();
        await t.pump(const Duration(milliseconds: 16));
      }
    });
    expect(done.captures, 1);
  });

  // The engine shows a texture's new frame without building one of Flutter's, so nothing here hears of it: the README tells how to paint a
  // playing video again.
  testWidgets('a texture is captured again when it is painted again', (
    t,
  ) async {
    await ready(t);
    final frames = AnimationController(
      vsync: t,
      duration: const Duration(seconds: 1),
    );
    addTearDown(frames.dispose);
    await t.pumpWidget(
      stage(
        Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _EveryFrame(frames),
                  child: const Texture(textureId: 0),
                ),
              ),
            ),
            const Positioned(
              left: 30,
              top: 40,
              child: Glass(child: SizedBox(width: 180, height: 60)),
            ),
            const Positioned(right: 0, bottom: 0, child: _Blink()),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    final still = await during(t, () async {
      t.state<_BlinkState>(find.byType(_Blink)).blink();
      await t.pump();
    });
    expect(still.captures, 0, reason: 'the texture is not painted');
    final playing = await during(t, () async {
      unawaited(frames.repeat());
    });
    frames.stop();
    expect(playing.captures, greaterThanOrEqualTo(39));
  });

  // On a phone every small picture costs a frame that much time, and a page change had some nine of them.
  // The bar at the top takes the glass that its edge lies over along in its picture. What had one of its own by then got a second in the same
  // frame.
  testWidgets('of a phone page that scrolls each glass is captured once', (
    t,
  ) async {
    await ready(t, size: const Size(402, 874));
    Widget page(ScrollController scroll) => GlassApp(
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(402, 874),
          padding: EdgeInsets.only(top: 54, bottom: 34),
        ),
        child: Overlay.wrap(
          child: Stack(
            children: [
              ListView(
                controller: scroll,
                padding: const EdgeInsets.only(top: 170),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: GlassSearchField(onChanged: (_) {}),
                  ),
                  for (var i = 0; i < 60; i++)
                    SizedBox(height: 44, child: Text('Row $i')),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: GlassNavigationBar(
                  title: const Text('Tasks'),
                  large: true,
                  controller: scroll,
                  trailing: [
                    GlassButtonGroup(
                      items: [
                        GlassBarItem(
                          icon: const SizedBox.square(dimension: 24),
                          semanticLabel: 'Add',
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 21,
                right: 21,
                bottom: 21,
                child: GlassTabBar(
                  index: 0,
                  onChanged: (_) {},
                  tabs: const [
                    GlassTab(label: 'One'),
                    GlassTab(label: 'Two'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await t.pumpWidget(page(scroll));
    await t.pumpAndSettle();
    final seen = <double, Seen>{};
    for (final from in [0.0, 30.0, 60.0, 90.0, 400.0]) {
      scroll.jumpTo(from);
      await t.pumpAndSettle();
      final captures = PageLayer.captures, blurs = Strips.blurs;
      scroll.jumpTo(from + 1);
      seen[from] = await see(t, Duration.zero);
      // The search field lies in the bar's edge at two of these.
      expect(
        Strips.blurs - blurs,
        lessThanOrEqualTo(from == 0 || from == 90 ? 16 : 12),
        reason: 'at $from',
      );
      expect(
        PageLayer.captures - captures,
        lessThanOrEqualTo(3),
        reason: 'at $from',
      );
    }
    // It looks as a page that has just come there, whose glass has no picture from before.
    for (final MapEntry(key: from, value: moving) in seen.entries) {
      final there = ScrollController(initialScrollOffset: from + 1);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(page(there));
      await t.pumpAndSettle();
      expect(
        moving.changed(await see(t), by: 3),
        Rect.zero,
        reason: 'at $from',
      );
      await t.pumpWidget(const SizedBox());
      there.dispose();
    }
  });

  testWidgets("in a page change each bar's edge is captured once", (t) async {
    await ready(t);
    final nav = GlobalKey<NavigatorState>();
    Widget page(String title, Color a, Color b) => ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: Stack(
        children: [
          Column(
            children: [
              for (var i = 0; i < 20; i++)
                ColoredBox(
                  color: i.isEven ? a : b,
                  child: const SizedBox(height: 20, width: double.infinity),
                ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: GlassNavigationBar(title: Text(title)),
          ),
        ],
      ),
    );
    await t.pumpWidget(
      GlassApp(
        navigatorKey: nav,
        home: page('Trees', const Color(0xFFFF3B30), const Color(0xFF0A84FF)),
      ),
    );
    await t.pumpAndSettle();
    // How many are taken in each frame of a change of pages.
    Future<List<int>> frames(VoidCallback go) async {
      go();
      await t.pump();
      final all = <int>[];
      for (var i = 0; i < 24; i++) {
        final before = PageLayer.captures;
        await t.pump(const Duration(milliseconds: 16));
        all.add(PageLayer.captures - before);
      }
      await t.pumpAndSettle();
      return all;
    }

    final push = await frames(
      () => nav.currentState!.push(
        GlassPageRoute<void>(
          builder: (_) =>
              page('Oak', const Color(0xFF34C759), const Color(0xFF000000)),
        ),
      ),
    );
    final pop = await frames(() => nav.currentState!.pop());
    // The two bars' edges, each once as the page sets off.
    expect((push.reduce((a, b) => a + b), pop.reduce((a, b) => a + b)), (1, 1));
  });
}

class _EveryFrame extends CustomPainter {
  const _EveryFrame(Listenable frames) : super(repaint: frames);

  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(_EveryFrame old) => false;
}

class _Blink extends StatefulWidget {
  const _Blink();

  @override
  State<_Blink> createState() => _BlinkState();
}

class _BlinkState extends State<_Blink> {
  var _on = false;

  void blink() => setState(() => _on = !_on);

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox.square(
      dimension: 4,
      child: ColoredBox(color: Color(_on ? 0xFFFFFFFF : 0xFF000000)),
    ),
  );
}
