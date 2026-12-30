// The glass: what it lets through, where it does, and how far an app turns it.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:hyper_design_ui/src/face/surface.dart'
    show debugHyperPicturesClips;

import 'support.dart';

const _shade = Color(0xFF2B5C98);

/// Stripes of black and white, 8 wide.
class _Stripes extends CustomPainter {
  const _Stripes();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    for (var x = 0.0; x < size.width; x += 16) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, 8, size.height),
        Paint()..color = const Color(0xFF000000),
      );
    }
  }

  @override
  bool shouldRepaint(_Stripes old) => false;
}

/// Red at the left, blue at the right.
class _Halves extends CustomPainter {
  const _Halves();

  @override
  void paint(Canvas canvas, Size size) {
    final half = Size(size.width / 2, size.height);
    canvas
      ..drawRect(Offset.zero & half, Paint()..color = const Color(0xFFFF0000))
      ..drawRect(
        Offset(half.width, 0) & half,
        Paint()..color = const Color(0xFF0000FF),
      );
  }

  @override
  bool shouldRepaint(_Halves old) => false;
}

Widget _over(Widget piece) => SizedBox(
  width: 320,
  height: 240,
  child: CustomPaint(
    painter: const _Stripes(),
    child: Center(child: piece),
  ),
);

const _pane = Key('pane');

Widget _glass({HyperMaterial material = HyperMaterial.glass}) => Builder(
  builder: (context) => HyperSurface(
    key: _pane,
    face: HyperFace(
      fill: HyperTheme.of(context).colors.bar,
      material: material,
      radius: 20,
    ),
    child: const SizedBox(width: 200, height: 120),
  ),
);

/// How far apart the lightest and the darkest place in the middle are.
Future<double> _range(WidgetTester tester) async {
  final picture = await seen(tester);
  final middle = tester.getCenter(find.byKey(_pane));
  final all = [
    for (var x = -40.0; x <= 40; x += 4)
      colorAt(tester, picture, middle + Offset(x, 0)).computeLuminance(),
  ];
  return all.reduce((a, b) => a > b ? a : b) -
      all.reduce((a, b) => a < b ? a : b);
}

void main() {
  testWidgets('glass blurs what lies behind it, the feel turns it', (
    tester,
  ) async {
    await show(tester, _over(_glass()));
    final standard = await _range(tester);
    expect(standard, lessThan(0.05), reason: 'the stripes have run together');

    await show(
      tester,
      _over(_glass()),
      feel: const HyperFeel(glass: HyperGlass(blur: 0)),
    );
    expect(await _range(tester), greaterThan(0.2), reason: 'clear');

    await show(
      tester,
      _over(_glass()),
      feel: const HyperFeel(glass: HyperGlass.off),
    );
    final solid = colorAt(
      tester,
      await seen(tester),
      tester.getCenter(find.byKey(_pane)),
    );
    expect(near(solid, HyperColors.light.page), isTrue, reason: '$solid');
    await clear(tester);
  });

  testWidgets('a dialog and a menu are solid on a plain page and glass over a '
      'picture', (tester) async {
    Widget piece(Color Function(HyperColors) fill, HyperBackdrop? backdrop) =>
        SizedBox(
          width: 320,
          height: 240,
          child: HyperScene(
            backdrop: backdrop,
            child: Center(
              child: Builder(
                builder: (context) => HyperSurface(
                  key: _pane,
                  face: HyperFace(
                    fill: fill(HyperTheme.of(context).colors),
                    material: HyperMaterial.glass,
                    lift: HyperLift.high,
                    radius: 22,
                  ),
                  child: const SizedBox(width: 200, height: 120),
                ),
              ),
            ),
          ),
        );
    const picture = HyperBackdrop(picture: CustomPaint(painter: _Halves()));
    for (final dark in [false, true]) {
      final own = dark ? HyperColors.dark : HyperColors.light;
      final theme = dark ? HyperThemeData.dark() : HyperThemeData.light();
      for (final fill in <Color Function(HyperColors)>[
        (colors) => colors.float,
        (colors) => colors.menu,
      ]) {
        await show(tester, piece(fill, null), theme: theme);
        var seenNow = await seen(tester);
        final box = tester.getRect(find.byKey(_pane));
        // To its very edge: no line runs round it.
        for (final at in [
          box.center,
          box.topCenter + const Offset(0, 0.5),
          box.centerRight - const Offset(0.5, 0),
        ]) {
          final color = colorAt(tester, seenNow, at);
          expect(near(color, fill(own)), isTrue, reason: '$at $color');
        }
        await show(tester, piece(fill, picture), theme: theme);
        seenNow = await seen(tester);
        final red = colorAt(
          tester,
          seenNow,
          box.centerLeft + const Offset(30, 0),
        );
        final blue = colorAt(
          tester,
          seenNow,
          box.centerRight - const Offset(30, 0),
        );
        expect(red.r, greaterThan(red.b + 0.1), reason: '$red');
        expect(blue.b, greaterThan(blue.r + 0.1), reason: '$blue');
      }
    }
    await clear(tester);
  });

  test('a colour of your own stays over a picture', () {
    const mine = Color(0xFFFFF4D6);
    final own = HyperColors.light.copyWith(menu: mine, bar: mine);
    expect(own.onPicture.menu, mine);
    expect(own.onPicture.bar, mine);
    expect(own.onPicture.float.a, lessThan(1));
    // A bar follows its page.
    const page = Color(0xFFFFF0F0);
    expect(
      HyperColors.light.copyWith(page: page).bar.withValues(alpha: 1),
      page,
    );
  });

  testWidgets('no words show through a bar that stands at the foot', (
    tester,
  ) async {
    for (final glass in [HyperGlass.full, HyperGlass.off]) {
      await show(
        tester,
        SizedBox(
          width: 370,
          height: 780,
          child: HyperScaffold(
            bar: HyperBarPlace.fixed,
            backdrop: const HyperBackdrop(shade: _shade),
            destinations: const [
              HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'One'),
              HyperDestination(icon: HyperIcon(HyperIcons.time), label: 'Two'),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            // Lines of black and white, as words would be.
            body: const CustomPaint(
              painter: _Stripes(),
              child: SizedBox.expand(),
            ),
          ),
        ),
        feel: HyperFeel(glass: glass),
      );
      final picture = await seen(tester);
      final between =
          (tester.getCenter(find.text('One')) +
              tester.getCenter(find.text('Two'))) /
          2;
      final light = [
        for (var x = -24.0; x <= 24; x += 2)
          colorAt(tester, picture, between + Offset(x, 0)).computeLuminance(),
      ];
      expect(
        light.reduce(math.max) - light.reduce(math.min),
        // Lines this wide leave a trace; unblurred they give 0.56.
        lessThan(0.15),
        reason: '$glass',
      );
    }
    await clear(tester);
  });

  // Flutter warns of a shader that reads a picture and leaves main() early: it
  // may not compile on Windows (flutter/flutter#190809).
  test('the edge that bends a picture has one way out', () {
    final source = File('shaders/bend.frag').readAsStringSync();
    final main = source.substring(source.indexOf('void main()'));
    expect(main, contains('fragColor'));
    expect(main, isNot(contains('return;')));
  });

  testWidgets('on a phone a ground goes past with its page', (tester) async {
    const size = Size(370, 780);
    final place = ValueNotifier(0);
    addTearDown(place.dispose);
    Widget app(int index) => SizedBox.fromSize(
      size: size,
      child: HyperScaffold(
        backdrop: index == 0
            ? const HyperBackdrop(picture: CustomPaint(painter: _Halves()))
            : null,
        destinations: const [
          HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
          HyperDestination(icon: HyperIcon(HyperIcons.time), label: 'Time'),
        ],
        selectedIndex: index,
        onDestinationSelected: (_) {},
        body: const SizedBox.expand(),
      ),
    );
    bool isPage(Color color) => near(color, HyperColors.light.page);
    await show(
      tester,
      ValueListenableBuilder(
        valueListenable: place,
        builder: (context, index, _) => app(index),
      ),
    );
    final home = tester.getRect(find.byType(HyperScaffold));
    Future<List<Color>> row() async {
      final picture = await seen(tester);
      return [
        for (var x = 5.0; x < size.width; x += 10)
          colorAt(tester, picture, home.topLeft + Offset(x, 200)),
      ];
    }

    expect((await row()).any(isPage), isFalse);
    // The first place lies to the left of the second, coming and going.
    for (final to in [1, 0]) {
      place.value = to;
      await tester.pump();
      var both = false;
      for (var i = 0; i < 40 && !both; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final now = await row();
        // One is as clear as the other: neither fades.
        final plain = now.where(isPage).length;
        both = plain > 5 && plain < now.length - 5;
        if (both) {
          expect(isPage(now.first), isFalse);
          expect(isPage(now.last), isTrue);
          expect(math.max(now.first.r, now.first.b), greaterThan(0.98));
          expect(math.min(now.first.r, now.first.b), lessThan(0.02));
        }
      }
      expect(both, isTrue);
      await tester.pumpAndSettle();
      expect((await row()).every(isPage), to == 1);
    }
    await clear(tester);
  });

  testWidgets('who asks for more contrast sees through nothing', (
    tester,
  ) async {
    await show(tester, _over(_glass()), strong: true);
    expect(await _range(tester), 0);
    await clear(tester);
  });

  testWidgets('on a ground of its own a page is of glass', (tester) async {
    late HyperThemeData inside;
    Widget page(HyperBackdrop? backdrop) => SizedBox(
      width: 320,
      height: 300,
      child: HyperScene(
        backdrop: backdrop,
        child: Center(
          child: HyperCard(
            key: _pane,
            child: SizedBox(
              width: 200,
              height: 120,
              child: Builder(
                builder: (context) {
                  inside = HyperTheme.of(context);
                  return const Text('Clear until four');
                },
              ),
            ),
          ),
        ),
      ),
    );
    Color words() => tester
        .renderObject<RenderParagraph>(
          find.descendant(
            of: find.text('Clear until four'),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style!
        .color!;

    const sky = HyperBackdrop(
      shade: _shade,
      picture: CustomPaint(painter: _Stripes()),
    );
    await show(tester, page(sky));
    expect(inside.colors.isScene, isTrue);
    expect(words(), const Color(0xFFFFFFFF));
    // The ground's own colour and what is behind come through.
    final card = colorAt(
      tester,
      await seen(tester),
      tester.getRect(find.byKey(_pane)).bottomCenter - const Offset(0, 20),
    );
    expect(card.b, greaterThan(card.r), reason: 'tinted: $card');
    expect(await _range(tester), lessThan(0.6));

    // Without one, a plain page.
    await show(tester, page(null));
    expect(inside.colors, HyperColors.light);
    expect(words(), HyperColors.light.ink);
    await clear(tester);
  });

  testWidgets('a page that opens over a ground of its own is plain', (
    tester,
  ) async {
    final pages = GlobalKey<NavigatorState>();
    await show(
      tester,
      SizedBox(
        width: 320,
        height: 500,
        child: HyperScene(
          backdrop: const HyperBackdrop(shade: _shade),
          child: Navigator(
            key: pages,
            onGenerateRoute: (_) => HyperPageRoute<void>(
              builder: (context) => const HyperScene(
                backdrop: HyperBackdrop(shade: _shade),
                child: Text('Weather'),
              ),
            ),
          ),
        ),
      ),
    );
    HyperColors at(String words) =>
        HyperTheme.of(tester.element(find.text(words))).colors;
    expect(at('Weather').isScene, isTrue);
    unawaited(
      pages.currentState!.push(
        HyperPageRoute<void>(builder: (context) => const Text('Places')),
      ),
    );
    await wait(tester);
    expect(at('Places'), HyperColors.light);
    await clear(tester);
  });

  testWidgets('a ground under the places tints the bar too', (tester) async {
    Widget app(HyperBackdrop? backdrop) => SizedBox(
      width: 370,
      height: 780,
      child: HyperScaffold(
        backdrop: backdrop,
        destinations: const [
          HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
          HyperDestination(icon: HyperIcon(HyperIcons.time), label: 'Time'),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: const SizedBox.expand(),
      ),
    );
    Color name() =>
        DefaultTextStyle.of(tester.element(find.text('Time'))).style.color!;
    await show(tester, app(const HyperBackdrop(shade: _shade)));
    expect(name().computeLuminance(), greaterThan(0.5));
    await show(tester, app(null));
    expect(name().computeLuminance(), lessThan(0.4));
    await clear(tester);
  });

  testWidgets('rows that open a choice, act, and say something', (
    tester,
  ) async {
    var acted = 0;
    await show(
      tester,
      Column(
        spacing: 12,
        children: [
          HyperListGroup(
            children: [
              HyperListTile.hint(
                title: const Text('Finish setting up'),
                onTap: () => acted++,
              ),
              HyperListTile.choice(
                title: const Text('Sort by'),
                value: const Text('Due date'),
                onTap: () => acted++,
              ),
              HyperListTile.link(
                title: const Text('Add a place'),
                onTap: () => acted++,
              ),
            ],
          ),
        ],
      ),
    );
    TextStyle of(String words) =>
        DefaultTextStyle.of(tester.element(find.text(words))).style;
    expect(of('Finish setting up').fontSize, lessThan(of('Sort by').fontSize!));
    expect(of('Add a place').color, HyperColors.light.accent);
    for (final words in ['Finish setting up', 'Sort by', 'Add a place']) {
      await tester.tap(find.text(words));
    }
    expect(acted, 3);
    await wait(tester);
    await clear(tester);
  });

  testWidgets('large text: the large title and the bar grow a little', (
    tester,
  ) async {
    Widget page() => SizedBox(
      width: 370,
      height: 780,
      child: HyperScaffold(
        destinations: const [
          HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
          HyperDestination(icon: HyperIcon(HyperIcons.time), label: 'Time'),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: const CustomScrollView(
          slivers: [
            HyperSliverAppBar(title: Text('Tasks'), largeTitle: Text('All')),
          ],
        ),
      ),
    );
    double high(String words) => tester.getSize(find.text(words)).height;
    await show(tester, page());
    final title = high('All'), name = high('Time');
    await show(tester, page(), scale: 2);
    expect(high('All') / title, closeTo(1.1, 0.03));
    expect(high('Time') / name, closeTo(1.3, 0.05));
    expect(tester.takeException(), isNull);
    await clear(tester);
  });

  testWidgets('a shadow is the same where the engine pictures each clip', (
    tester,
  ) async {
    addTearDown(() => debugHyperPicturesClips = null);
    Widget piece() => const SizedBox(
      width: 160,
      height: 90,
      child: HyperSurface(
        face: HyperFace(
          fill: Color(0x80FFFFFF),
          lift: HyperLift.low,
          smooth: HyperFace.soft,
        ),
      ),
    );
    Future<List<Color>> across() async {
      final box = tester.getRect(find.byType(HyperSurface));
      final picture = await seen(tester);
      return [
        for (var y = -30.0; y <= 30; y += 2)
          colorAt(tester, picture, box.bottomCenter + Offset(0, y)),
      ];
    }

    await show(tester, piece());
    expect(find.byType(HyperSurface), paints..clipPath());
    final cut = await across();
    debugHyperPicturesClips = true;
    await show(tester, const SizedBox());
    await show(tester, piece());
    expect(find.byType(HyperSurface), isNot(paints..clipPath()));
    final whole = await across();
    expect(cut.first, isNot(cut.last));
    for (final (i, color) in cut.indexed) {
      expect(near(whole[i], color, 0.02), isTrue, reason: '$i');
    }
    await clear(tester);
  });
}
