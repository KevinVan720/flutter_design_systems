// The soft colour behind a page.
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

import 'support.dart';

void main() {
  const window = Size(400, 800);

  Future<ColorOf> open(
    WidgetTester tester,
    Widget home, {
    OneFeel? feel,
    Brightness brightness = Brightness.light,
    bool contrast = false,
    Size size = window,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(highContrast: contrast);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      OneApp(
        debugShowCheckedModeBanner: false,
        brightness: brightness,
        feel: feel,
        home: home,
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    final picture = await seen(tester);
    return (Offset at) => colorAt(tester, picture, at);
  }

  Widget page([OneGlow? glow = const OneGlow()]) => OneScreen(
    glow: glow,
    slivers: const [
      SliverToBoxAdapter(child: SizedBox(height: 580)),
      SliverToBoxAdapter(
        child: OneCard(child: SizedBox(width: 200, height: 40)),
      ),
    ],
  );

  final soft = OneGlow.colorFor(OneColors.light.accent);

  testWidgets('it is the page at the top and strongest lower down', (
    tester,
  ) async {
    final at = await open(tester, page());
    expect(near(at(const Offset(200, 4)), OneColors.light.page), isTrue);
    expect(near(at(const Offset(200, 570)), soft), isTrue);
    // Weaker at the sides.
    final side = at(const Offset(2, 570));
    expect(side.r, greaterThan(soft.r));
    expect(side.r, lessThan(OneColors.light.page.r));
    await clear(tester);
  });

  testWidgets('it can be off, and is for who asks for more contrast', (
    tester,
  ) async {
    for (final (feel, contrast) in [
      (const OneFeel(glow: 0), false),
      (null, true),
    ]) {
      final at = await open(tester, page(), feel: feel, contrast: contrast);
      final top = at(const Offset(200, 4));
      expect(near(at(const Offset(200, 570)), top), isTrue);
    }
    final at = await open(tester, page(null));
    expect(near(at(const Offset(200, 570)), OneColors.light.page), isTrue);
    await clear(tester);
  });

  testWidgets('another colour, page and place', (tester) async {
    const glow = OneGlow(
      color: Color(0xFFF9EDA8),
      page: Color(0xFFD7F5FF),
      place: Alignment(0, -0.8),
    );
    final at = await open(tester, page(glow));
    expect(near(at(const Offset(200, 80)), glow.color!), isTrue);
    expect(near(at(const Offset(200, 570)), glow.page!), isTrue);
    // A card lets some of it through.
    final card = at(const Offset(200, 620));
    expect(near(card, OneColors.light.card, 0.01), isFalse);
    expect(card.r, greaterThan(glow.page!.r));
    await clear(tester);
  });

  testWidgets('dark', (tester) async {
    final at = await open(tester, page(), brightness: Brightness.dark);
    final dark = OneGlow.colorFor(
      OneColors.dark.accent,
      brightness: Brightness.dark,
    );
    expect(near(at(const Offset(200, 4)), OneColors.dark.page), isTrue);
    expect(near(at(const Offset(200, 570)), dark), isTrue);
    await clear(tester);
  });

  testWidgets('in a wide window it goes on behind the list at the side', (
    tester,
  ) async {
    Widget frame(OneGlow? glow) => OneScaffold(
      glow: glow,
      destinations: const [
        OneDestination(icon: OneIcon(OneIcons.home), label: 'Today'),
        OneDestination(icon: OneIcon(OneIcons.clock), label: 'Time'),
      ],
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: page(glow),
    );
    const size = Size(1200, 800), glow = OneGlow();
    final at = await open(tester, frame(glow), size: size);
    // The same on both sides of the seam, in the list and on the page.
    for (final y in [300.0, 540.0, 780.0]) {
      expect(near(at(Offset(294, y)), at(Offset(299, y))), isTrue);
    }
    expect(near(at(const Offset(280, 540)), OneColors.light.page), isFalse);
    final plain = await open(tester, frame(null), size: size);
    expect(near(plain(const Offset(280, 540)), OneColors.light.page), isTrue);
    await clear(tester);
  });

  testWidgets('a page opened over it is plain', (tester) async {
    await open(tester, page());
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(OnePageRoute<void>(builder: (_) => page(null)));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final picture = await seen(tester);
    expect(
      near(
        colorAt(tester, picture, const Offset(200, 570)),
        OneColors.light.page,
      ),
      isTrue,
    );
    await clear(tester);
  });
}

typedef ColorOf = Color Function(Offset at);
