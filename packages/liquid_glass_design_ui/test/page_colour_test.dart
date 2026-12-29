import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/ground.dart' show Ground;

import 'scene.dart';

// A page brings the app's page colour with it: one without a ground of its own covers the page before it on its whole way.
void main() {
  SceneBinding.instance;

  const red = Color(0xFFFF0000),
      blue = Color(0xFF0000FF),
      grey = Color(0xFFF2F2F7),
      clear = Color(0x00000000),
      size = Size(402, 700);
  final nav = GlobalKey<NavigatorState>();

  Matcher like(Color c) => predicate<List<int>>(
    (seen) => [
      c.r * 255,
      c.g * 255,
      c.b * 255,
    ].indexed.every((e) => (seen[e.$1] - e.$2).abs() <= 1),
    'the colour $c',
  );

  Widget app({
    Color? pageColor,
    Brightness? brightness,
    TransitionBuilder? builder,
    Widget home = const ColoredBox(color: red, child: SizedBox.expand()),
  }) => GlassApp(
    navigatorKey: nav,
    pageColor: pageColor,
    brightness: brightness,
    builder: builder,
    home: home,
  );

  // A page with nothing but two words in its middle.
  Widget bare(BuildContext _) => const Center(child: Text('Second'));

  Future<void> show(WidgetTester t, Widget app) async {
    await ready(t, size: size);
    await t.pumpWidget(app);
    await t.pumpAndSettle();
  }

  // Part of the way both pages lie here: the new one has come so far, and the one beneath hasn't left it.
  const there = Offset(280, 120);
  Future<List<int>> midway(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    return (await see(t)).colour(there);
  }

  for (final (brightness, colour) in [
    (Brightness.light, const Color(0xFFFFFFFF)),
    (Brightness.dark, const Color(0xFF000000)),
  ]) {
    for (final (name, dialog, less) in [
      ('a page', false, false),
      ('a full-screen dialog', true, false),
      ('a page with Reduce Motion', false, true),
    ]) {
      testWidgets('$name covers the one before, ${brightness.name}', (t) async {
        if (less) {
          t.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
        }
        await show(t, app(brightness: brightness));
        nav.currentState!.push(
          GlassPageRoute<void>(fullscreenDialog: dialog, builder: bare),
        );
        expect(await midway(t), like(colour));
        await t.pumpAndSettle();
        expect((await see(t)).colour(there), like(colour));
        nav.currentState!.pop();
        await t.pump();
        await t.pump(const Duration(milliseconds: 32));
        expect((await see(t)).colour(there), like(colour));
        await t.pumpAndSettle();
        expect((await see(t)).colour(there), like(red));
      });
    }
  }

  testWidgets('it covers it under a finger that takes it back', (t) async {
    await show(t, app());
    nav.currentState!.push(GlassPageRoute<void>(builder: bare));
    await t.pumpAndSettle();
    final finger = await t.startGesture(const Offset(4, 400));
    await finger.moveBy(const Offset(120, 0));
    await finger.moveBy(const Offset(80, 0));
    await t.pump();
    final seen = await see(t);
    expect(seen.colour(there), like(const Color(0xFFFFFFFF)));
    expect(seen.colour(const Offset(60, 120))[1], lessThan(20));
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets('one that grows out of a card has it from the start', (t) async {
    const card = ValueKey('card');
    await show(
      t,
      app(
        home: const ColoredBox(
          color: red,
          child: Center(
            child: GlassSource(
              key: card,
              shape: GlassShape.rounded(20),
              child: SizedBox(
                width: 200,
                height: 200,
                child: ColoredBox(color: blue),
              ),
            ),
          ),
        ),
      ),
    );
    nav.currentState!.push(GlassPageRoute<void>(from: card, builder: bare));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    // Beside its words, where the card was and the page before it lies.
    expect(
      (await see(t)).colour(const Offset(201, 300)),
      like(const Color(0xFFFFFFFF)),
    );
    await t.pumpAndSettle();
  });

  testWidgets('without animations it is there at once', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await show(t, app());
    nav.currentState!.push(GlassPageRoute<void>(builder: bare));
    await t.pump();
    await t.pump();
    expect((await see(t)).colour(there), like(const Color(0xFFFFFFFF)));
  });

  testWidgets('a clear page colour leaves a picture behind all pages', (
    t,
  ) async {
    await show(
      t,
      app(
        pageColor: clear,
        builder: (_, child) => ColoredBox(color: blue, child: child),
        home: const SizedBox.expand(),
      ),
    );
    expect((await see(t)).colour(there), like(blue));
    late Color? ground;
    nav.currentState!.push(
      GlassPageRoute<void>(
        builder: (context) {
          ground = Ground.of(context);
          return bare(context);
        },
      ),
    );
    // Darker by the shade on the page beneath alone.
    expect((await midway(t))[2], greaterThan(220));
    await t.pumpAndSettle();
    expect((await see(t)).colour(there), like(blue));
    expect(ground, isNull);
  });

  testWidgets('it follows the app while the page is open', (t) async {
    await show(t, app());
    nav.currentState!.push(GlassPageRoute<void>(builder: bare));
    await t.pumpAndSettle();
    await t.pumpWidget(app(pageColor: grey));
    await t.pumpAndSettle();
    expect((await see(t)).colour(there), like(grey));
    await t.pumpWidget(app(brightness: Brightness.dark));
    await t.pumpAndSettle();
    expect((await see(t)).colour(there), like(const Color(0xFF000000)));
  });

  testWidgets('a page has a colour of its own, and its parts know it', (
    t,
  ) async {
    await show(t, app());
    late Color? ground;
    nav.currentState!.push(
      GlassPageRoute<void>(
        pageColor: grey,
        builder: (context) {
          ground = Ground.of(context);
          return bare(context);
        },
      ),
    );
    expect(await midway(t), like(grey));
    await t.pumpAndSettle();
    expect((await see(t)).colour(there), like(grey));
    expect(ground, grey);
  });

  testWidgets('so has a GlassPage, and it changes with the app', (t) async {
    await ready(t, size: size);
    Widget pages(Color? colour) => GlassApp(
      home: Navigator(
        pages: [
          GlassPage<void>(
            key: const ValueKey('page'),
            pageColor: colour,
            child: const Center(child: Text('Page')),
          ),
        ],
        onDidRemovePage: (_) {},
      ),
    );
    for (final (told, seen) in [
      (grey, grey),
      (red, red),
      (null, const Color(0xFFFFFFFF)),
    ]) {
      await t.pumpWidget(pages(told));
      await t.pumpAndSettle();
      expect((await see(t)).colour(there), like(seen));
    }
  });

  testWidgets('a page that opens on a card or a sheet lets it show', (t) async {
    final inner = GlobalKey<NavigatorState>();
    Widget navigator() => SizedBox(
      height: 200,
      child: Navigator(
        key: inner,
        onGenerateRoute: (_) =>
            GlassPageRoute<void>(builder: (_) => const SizedBox.expand()),
      ),
    );
    await show(
      t,
      app(
        pageColor: red,
        home: Center(child: GlassCard(child: navigator())),
      ),
    );
    final at = t.getCenter(find.byType(GlassCard));
    expect((await see(t)).colour(at), like(const Color(0xFFFFFFFF)));

    await show(
      t,
      app(
        pageColor: red,
        home: GlassSheet(
          open: true,
          heights: const [.5],
          content: (_) => navigator(),
          child: const SizedBox.expand(),
        ),
      ),
    );
    final sheet = await see(t),
        inside = t.getCenter(find.byType(Navigator).last);
    // Glass over red, not red.
    expect(sheet.colour(inside)[1], greaterThan(60));
  });

  testWidgets('without a GlassHost nothing is laid', (t) async {
    await ready(t, size: size);
    await t.pumpWidget(
      WidgetsApp(
        color: red,
        navigatorKey: nav,
        pageRouteBuilder: <T>(settings, builder) =>
            GlassPageRoute<T>(settings: settings, builder: builder),
        builder: (_, child) => ColoredBox(color: blue, child: child),
        home: const SizedBox.expand(),
      ),
    );
    nav.currentState!.push(
      GlassPageRoute<void>(builder: (_) => const SizedBox.expand()),
    );
    await t.pumpAndSettle();
    expect((await see(t)).colour(there), like(blue));
  });
}
