import 'dart:async';
import 'dart:typed_data';

import 'package:backlit_ui/backlit_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _dark = BacklitFace(fill: Color(0xFF37343A));
const _lit = BacklitFace(fill: Color(0xFF060507), lamp: BacklitLamp());

// What is filmed: a wall of 260 by 160 with the piece in its middle.
const _wide = 260;
const _high = 160;
final _shot = GlobalKey();

class _Picture {
  _Picture(this.data);
  final ByteData data;

  List<int> at(int x, int y) => [
    for (var k = 0; k < 3; k++) data.getUint8((y * _wide + x) * 4 + k),
  ];

  int chroma(int x, int y) {
    final p = at(x, y)..sort();
    return p[2] - p[0];
  }

  int light(int x, int y) => at(x, y).fold(0, (a, b) => a + b);

  /// The most colour of any point.
  int get most {
    var most = 0;
    for (var y = 0; y < _high; y++) {
      for (var x = 0; x < _wide; x++) {
        final c = chroma(x, y);
        if (c > most) most = c;
      }
    }
    return most;
  }

  bool same(_Picture other, [Rect? within]) {
    final r = within ?? const Rect.fromLTWH(0, 0, _wide * 1.0, _high * 1.0);
    for (var y = r.top.round(); y < r.bottom.round(); y++) {
      for (var x = r.left.round(); x < r.right.round(); x++) {
        final a = at(x, y), b = other.at(x, y);
        for (var k = 0; k < 3; k++) {
          if ((a[k] - b[k]).abs() > 1) return false;
        }
      }
    }
    return true;
  }
}

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    BacklitEffects effects = BacklitEffects.full,
    RawMotionMode motion = RawMotionMode.full,
    bool light = false,
  }) => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: RawMotionScope(
        mode: motion,
        child: BacklitTheme(
          data: light
              ? BacklitThemeData.light(effects: effects)
              : BacklitThemeData.dark(effects: effects),
          child: Center(
            child: RepaintBoundary(
              key: _shot,
              child: SizedBox(
                width: _wide * 1.0,
                height: _high * 1.0,
                child: BacklitWall(
                  isBounded: false,
                  child: Center(child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Future<_Picture> picture(WidgetTester tester) async {
    final box =
        _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    return (await tester.runAsync(() async {
      final image = await box.toImage();
      final data = await image.toByteData();
      image.dispose();
      return _Picture(data!);
    }))!;
  }

  const small = SizedBox(width: 90, height: 40);

  setUp(() async {
    // The program loads outside the tests' clock.
    await TestWidgetsFlutterBinding.instance.runAsync(BacklitProgram.load);
  });

  testWidgets('a dark piece throws no light and asks for no frame', (
    tester,
  ) async {
    await pump(tester, const BacklitSurface(face: _dark, child: small));
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect((await picture(tester)).most, lessThan(8));
  });

  testWidgets('light falls on the wall round a piece, not on its face', (
    tester,
  ) async {
    await pump(tester, const BacklitSurface(face: _lit, child: small));
    expect(tester.binding.hasScheduledFrame, isFalse);
    final p = await picture(tester);
    // The piece is at 85, 60 to 175, 100.
    expect(p.at(130, 80), [6, 5, 7]);
    expect(p.at(130, 62), [6, 5, 7]);
    // Nearly white beside it, further out in the lamps' colours: warm above
    // and cool below.
    expect(p.light(100, 58), greaterThan(560));
    final above = p.at(100, 46), below = p.at(160, 114);
    expect(above[0], greaterThan(above[2] + 20));
    expect(below[2], greaterThan(below[0] + 20));
    // Less and less of it, and none far away.
    expect(p.light(100, 58), greaterThan(p.light(100, 50)));
    expect(p.light(100, 50), greaterThan(p.light(100, 38)));
    expect(p.light(2, 156), lessThan(100));
  });

  testWidgets('plain takes all light away', (tester) async {
    await pump(
      tester,
      const BacklitSurface(
        face: _lit,
        states: {WidgetState.hovered},
        child: small,
      ),
      effects: BacklitEffects.plain,
    );
    await tester.pumpAndSettle();
    expect((await picture(tester)).most, lessThan(8));
  });

  testWidgets('the nearest effects win over the theme', (tester) async {
    await pump(
      tester,
      const BacklitSurface(
        face: _lit,
        effects: BacklitEffects.full,
        child: small,
      ),
      effects: BacklitEffects.plain,
    );
    expect((await picture(tester)).most, greaterThan(50));
  });

  testWidgets('light falls behind a neighbour, never over it', (tester) async {
    await pump(
      tester,
      const Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          BacklitSurface(face: _lit, child: small),
          BacklitSurface(face: _dark, child: small),
        ],
      ),
    );
    final p = await picture(tester);
    // The neighbour begins at 136; past the smooth edge it has its own colour.
    for (final x in [140, 150, 180]) {
      expect(p.at(x, 80), [0x37, 0x34, 0x3A], reason: 'at $x');
    }
    expect(p.light(130, 80), greaterThan(150));
  });

  testWidgets('over a page light leaves dark words dark', (tester) async {
    // A word stands at 105, 48 to 125, 56, just above the piece.
    Widget page(Color? over) => Stack(
      alignment: Alignment.center,
      children: [
        const SizedBox.expand(),
        if (over != null)
          const Positioned(
            left: 105,
            top: 48,
            child: SizedBox(
              width: 20,
              height: 8,
              child: ColoredBox(color: Color(0xFF1B1A1D)),
            ),
          ),
        BacklitSurface(face: _lit, over: over, child: small),
      ],
    );
    final wall = BacklitThemeData.light().colors.wall;
    await pump(tester, page(null), light: true);
    final onWall = await picture(tester);
    await pump(tester, page(wall), light: true);
    await tester.pumpAndSettle();
    final over = await picture(tester);
    expect(over.light(115, 52), lessThan(230));
    // Beside the word the wall looks as it does under the piece's own light.
    for (final (x, y) in const [(100, 58), (100, 50), (150, 110), (70, 80)]) {
      for (var k = 0; k < 3; k++) {
        expect(
          (over.at(x, y)[k] - onWall.at(x, y)[k]).abs(),
          lessThan(3),
          reason: '$x, $y',
        );
      }
    }
  });

  testWidgets('pieces that float side by side share a clear wall', (
    tester,
  ) async {
    for (final light in [false, true]) {
      await pump(
        tester,
        const BacklitWall.clear(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              BacklitSurface(face: _lit, over: Color(0x00000000), child: small),
              BacklitSurface(face: _lit, over: Color(0x00000000), child: small),
            ],
          ),
        ),
        light: light,
      );
      final p = await picture(tester);
      // The first ends at 124, the second begins at 136.
      for (final x in [60, 118, 142, 200]) {
        expect(p.at(x, 80), [6, 5, 7], reason: 'at $x');
      }
      expect(p.light(130, 80), greaterThan(300));
    }
  });

  testWidgets('two lamps side by side add up without a seam', (tester) async {
    Widget row({required bool first, required bool second}) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 40,
      children: [
        BacklitSurface(face: first ? _lit : _dark, child: small),
        BacklitSurface(face: second ? _lit : _dark, child: small),
      ],
    );
    await pump(tester, row(first: true, second: true));
    final both = await picture(tester);
    await pump(tester, row(first: true, second: false));
    await tester.pumpAndSettle();
    final one = await picture(tester);
    for (var x = 114; x < 146; x++) {
      expect(both.light(x, 80), greaterThanOrEqualTo(one.light(x, 80) - 3));
      if (x > 114) {
        expect((both.light(x, 80) - both.light(x - 1, 80)).abs(), lessThan(90));
      }
    }
    expect(both.light(130, 80), greaterThan(one.light(130, 80) + 10));
  });

  testWidgets('light ends softly where a scroll area cuts its piece', (
    tester,
  ) async {
    final scroll = ScrollController(initialScrollOffset: 74);
    addTearDown(scroll.dispose);
    await pump(
      tester,
      SizedBox(
        width: 240,
        height: 120,
        child: SingleChildScrollView(
          controller: scroll,
          child: const Column(
            children: [
              SizedBox(height: 60),
              BacklitSurface(face: _lit, child: small),
              SizedBox(height: 400),
            ],
          ),
        ),
      ),
    );
    final p = await picture(tester);
    // The area begins at 20 and cuts the piece; beside the piece the light
    // comes up from nothing there.
    var most = 0;
    for (var y = 1; y < 70; y++) {
      final step = (p.light(80, y) - p.light(80, y - 1)).abs();
      if (step > most) most = step;
    }
    expect(p.light(80, 40), greaterThan(140));
    expect(most, lessThan(60));
  });

  testWidgets('light ends softly at the edge of the panel it falls on', (
    tester,
  ) async {
    await pump(
      tester,
      const BacklitSurface(
        face: BacklitFace(fill: Color(0xFF28262A), radius: 20),
        isWall: true,
        child: Padding(
          padding: EdgeInsets.all(8),
          child: BacklitSurface(face: _lit, child: small),
        ),
      ),
    );
    final p = await picture(tester);
    // The panel ends at 52: outside there is only the wall, inside the light
    // is nearly gone where the panel is.
    expect(p.at(130, 48), [0x1B, 0x1A, 0x1D]);
    expect(p.light(130, 53), lessThan(150));
    expect(p.light(130, 58), greaterThan(220));
  });

  testWidgets('light goes with its piece when a list scrolls', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await pump(
      tester,
      SingleChildScrollView(
        controller: scroll,
        child: const Column(
          children: [
            SizedBox(height: 80),
            BacklitSurface(face: _lit, child: small),
            SizedBox(height: 400),
          ],
        ),
      ),
    );
    final before = await picture(tester);
    scroll.jumpTo(20);
    await tester.pump();
    final after = await picture(tester);
    for (var y = 50; y < 130; y += 3) {
      for (var x = 60; x < 200; x += 7) {
        expect(
          (after.light(x, y - 20) - before.light(x, y)).abs(),
          lessThan(6),
          reason: '$x, $y',
        );
      }
    }
  });

  testWidgets('light that moves paints nothing else again', (tester) async {
    var painted = 0;
    Widget build(Set<WidgetState> states) => BacklitTouch(
      child: BacklitSurface(
        face: _lit,
        states: states,
        child: CustomPaint(
          painter: _Counter(() => painted++),
          size: const Size(90, 38),
        ),
      ),
    );
    await pump(tester, build(const {}));
    await pump(tester, build(const {WidgetState.hovered}));
    await tester.pump(const Duration(milliseconds: 16));
    painted = 0;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(painted, 0);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a press pushes the light in, narrow and bright', (tester) async {
    Widget build(Set<WidgetState> states) =>
        BacklitSurface(face: _lit, states: states, child: small);
    await pump(tester, build(const {}));
    final rest = await picture(tester);
    await pump(tester, build(const {WidgetState.pressed}));
    await tester.pumpAndSettle();
    final pressed = await picture(tester);
    expect(pressed.light(100, 44), lessThan(rest.light(100, 44)));
    expect(pressed.light(100, 59), greaterThanOrEqualTo(rest.light(100, 59)));
  });

  testWidgets('an opening is full of light up to its level', (tester) async {
    await pump(
      tester,
      const BacklitSurface(
        face: BacklitFace.opening(
          fill: Color(0xFF0F0E10),
          radius: 8,
          level: 0.5,
        ),
        child: SizedBox(width: 160, height: 16),
      ),
    );
    final p = await picture(tester);
    expect(p.light(80, 80), greaterThan(500));
    expect(p.light(190, 80), lessThan(90));
  });

  Widget busy() => const BacklitSurface(face: _lit, busy: true, child: small);

  for (final (name, piece) in [
    ('a busy piece', busy()),
    (
      'an endless bar',
      const SizedBox(width: 90, child: BacklitProgressBar(value: null)),
    ),
  ]) {
    testWidgets('$name stands still while it is scrolled away', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await pump(
        tester,
        SizedBox(
          height: 300,
          child: SingleChildScrollView(
            controller: scroll,
            child: Column(children: [piece, const SizedBox(height: 900)]),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(await framesInASecond(tester), greaterThan(10));
      scroll.jumpTo(400);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(await framesInASecond(tester), 0);
      scroll.jumpTo(0);
      await tester.pump();
      expect(await framesInASecond(tester), greaterThan(10));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('$name stands still under a dialog and a page', (tester) async {
      final inner = GlobalKey<NavigatorState>();
      // A navigator inside a page hears of what covers that page.
      await tester.pumpWidget(
        BacklitApp(
          home: Navigator(
            key: inner,
            onGenerateRoute: (_) => PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => Center(child: piece),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(await framesInASecond(tester), greaterThan(10));
      final context = tester.element(find.byWidget(piece));
      unawaited(
        showBacklitDialog<void>(
          context: context,
          builder: (_) => const BacklitDialog(title: Text('Delete?')),
        ),
      );
      await tester.pump();
      // What covers it comes to rest first.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(await framesInASecond(tester), 0);
      Navigator.of(context, rootNavigator: true).pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(await framesInASecond(tester), greaterThan(10));
      inner.currentState!.push(
        BacklitPageRoute<void>(builder: (_) => const SizedBox.expand()),
      );
      await tester.pump();
      // What covers it comes to rest first.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(await framesInASecond(tester), 0);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a new theme changes a piece together with its words', (
    tester,
  ) async {
    Widget box(Color fill) => BacklitSurface(
      face: BacklitFace(fill: fill),
      child: small,
    );
    Future<int> middle() async => (await picture(tester)).at(130, 80).first;
    await pump(tester, box(const Color(0xFF262626)));
    expect(await middle(), 0x26);
    await pump(tester, box(const Color(0xFFFFFFFF)), light: true);
    await tester.pump();
    expect(await middle(), 0xFF);
    // Under one theme it moves there.
    await pump(tester, box(const Color(0xFF808080)), light: true);
    await tester.pump(const Duration(milliseconds: 16));
    expect(await middle(), greaterThan(0x80));
    await tester.pumpAndSettle();
  });

  testWidgets('what is wrong stays red without light', (tester) async {
    await pump(
      tester,
      const BacklitCheckbox(value: false, onChanged: _nothing, isError: true),
      effects: BacklitEffects.plain,
    );
    await tester.pumpAndSettle();
    expect((await picture(tester)).most, greaterThan(60));
  });
}

/// How many frames are asked for in one second in which nothing is touched.
Future<int> framesInASecond(WidgetTester tester) async {
  var frames = 0;
  for (var i = 0; i < 100; i++) {
    await tester.binding.delayed(const Duration(milliseconds: 10));
    if (SchedulerBinding.instance.hasScheduledFrame) {
      frames++;
      await tester.pump();
    }
  }
  return frames;
}

void _nothing(bool? value) {}

class _Counter extends CustomPainter {
  _Counter(this.painted);

  final VoidCallback painted;

  @override
  void paint(Canvas canvas, Size size) => painted();

  @override
  bool shouldRepaint(_Counter old) => false;
}
