import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core/ui_core.dart';

const _flare = AuroraFlare(height: 19);
const _grey = AuroraFace(fill: Color(0xFF262626));
const _lit = AuroraFace(fill: Color(0xFF1D1D1D), flare: _flare);

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    AuroraEffects effects = AuroraEffects.full,
    RawMotionMode motion = RawMotionMode.full,
  }) => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: RawMotionScope(
        mode: motion,
        child: AuroraTheme(
          data: AuroraThemeData.dark(effects: effects),
          child: ColoredBox(
            color: AuroraColors.dark.ground,
            child: Center(child: RepaintBoundary(child: child)),
          ),
        ),
      ),
    ),
  );

  RenderAuroraSurface surface(WidgetTester tester) =>
      tester.renderObject(find.byType(AuroraSurface));

  Future<ByteData> pixels(WidgetTester tester) async {
    final boundary = tester.renderObject(
      find
          .ancestor(
            of: find.byType(AuroraSurface).first,
            matching: find.byType(RepaintBoundary),
          )
          .first,
    ) as RenderRepaintBoundary;
    return (await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return data!;
    }))!;
  }

  double chroma(ByteData data) {
    var most = 0;
    for (var i = 0; i < data.lengthInBytes; i += 4) {
      final r = data.getUint8(i);
      final g = data.getUint8(i + 1);
      final b = data.getUint8(i + 2);
      final high = r > g ? (r > b ? r : b) : (g > b ? g : b);
      final low = r < g ? (r < b ? r : b) : (g < b ? g : b);
      if (high - low > most) most = high - low;
    }
    return most.toDouble();
  }

  setUp(() async {
    // The program loads outside the tests' clock.
    await TestWidgetsFlutterBinding.instance.runAsync(AuroraProgram.load);
  });

  testWidgets('a grey piece draws no light and asks for no frame', (
    tester,
  ) async {
    await pump(
      tester,
      const AuroraSurface(face: _grey, child: SizedBox(width: 90, height: 38)),
    );
    expect(surface(tester).alwaysNeedsCompositing, isFalse);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(chroma(await pixels(tester)), 0);
  });

  testWidgets('a lit piece shows colours and is at rest', (tester) async {
    await pump(
      tester,
      const AuroraSurface(face: _lit, child: SizedBox(width: 90, height: 38)),
    );
    expect(surface(tester).alwaysNeedsCompositing, isTrue);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(chroma(await pixels(tester)), greaterThan(80));
  });

  testWidgets('plain takes every colour away', (tester) async {
    await pump(
      tester,
      const AuroraSurface(
        face: _lit,
        states: {WidgetState.hovered},
        child: SizedBox(width: 90, height: 38),
      ),
      effects: AuroraEffects.plain,
    );
    await tester.pumpAndSettle();
    expect(surface(tester).alwaysNeedsCompositing, isFalse);
    expect(chroma(await pixels(tester)), 0);
  });

  testWidgets('the nearest effects win over the theme', (tester) async {
    await pump(
      tester,
      const AuroraSurface(
        face: _lit,
        effects: AuroraEffects.full,
        child: SizedBox(width: 90, height: 38),
      ),
      effects: AuroraEffects.plain,
    );
    expect(chroma(await pixels(tester)), greaterThan(80));
  });

  testWidgets('light stays inside the outline', (tester) async {
    await pump(
      tester,
      const AuroraSurface(
        face: _lit,
        busy: true,
        child: SizedBox(width: 90, height: 38),
      ),
      motion: RawMotionMode.reduced,
    );
    await tester.pumpAndSettle();
    final data = await pixels(tester);
    for (final (x, y) in [(0, 0), (89, 0), (0, 37), (89, 37), (2, 35)]) {
      expect(data.getUint8((y * 90 + x) * 4 + 3), 0, reason: '$x, $y');
    }
  });

  testWidgets('light that moves paints nothing else again', (tester) async {
    var painted = 0;
    Widget build(Set<WidgetState> states) => AuroraTouch(
      child: AuroraSurface(
        face: _lit,
        states: states,
        child: CustomPaint(
          painter: _Counter(() => painted++),
          size: const Size(90, 38),
        ),
      ),
    );
    await pump(tester, build(const {}));
    painted = 0;
    await pump(tester, build(const {WidgetState.hovered}));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(painted, 0);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a running piece drifts thirty times a second at most', (
    tester,
  ) async {
    await pump(
      tester,
      const AuroraSurface(
        face: _lit,
        running: true,
        child: SizedBox(width: 90, height: 38),
      ),
    );
    await tester.pumpAndSettle();
    var frames = 0;
    for (var i = 0; i < 100; i++) {
      await tester.binding.delayed(const Duration(milliseconds: 10));
      if (SchedulerBinding.instance.hasScheduledFrame) {
        frames++;
        await tester.pump();
      }
    }
    expect(frames, inInclusiveRange(25, 31));

    // None under Reduce Motion.
    await pump(
      tester,
      const AuroraSurface(
        face: _lit,
        running: true,
        child: SizedBox(width: 90, height: 38),
      ),
      motion: RawMotionMode.reduced,
    );
    await tester.pumpAndSettle();
    await tester.binding.delayed(const Duration(milliseconds: 200));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}

class _Counter extends CustomPainter {
  _Counter(this.painted);

  final VoidCallback painted;

  @override
  void paint(Canvas canvas, Size size) => painted();

  @override
  bool shouldRepaint(_Counter old) => false;
}
