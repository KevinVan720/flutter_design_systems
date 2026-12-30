// DesignBlurCheck: a blur of half a pixel or less is named wherever it is
// painted, and nothing else is.
library;

import 'dart:ui' show Vertices;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart'
    show RawBoxDecoration, RawShapeDecoration, paintSoftShadow;
import 'package:ui_core_test/ui_core_test.dart';

class _Key extends CustomPainter {
  const _Key(this.blur);
  final MaskFilter? blur;

  @override
  void paint(Canvas canvas, Size size) {
    final key = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(10),
    );
    canvas
      ..save()
      ..translate(0, 1)
      ..drawRRect(key, Paint()..maskFilter = blur)
      ..restore()
      ..drawRRect(key, Paint());
  }

  @override
  bool shouldRepaint(_Key old) => old.blur != blur;
}

// Paints by the frame's time, which there is only in a frame.
class _Timed extends CustomPainter {
  const _Timed();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..color = Color.fromRGBO(
        SchedulerBinding.instance.currentFrameTimeStamp.inMilliseconds % 255,
        0,
        0,
        1,
      ),
  );

  @override
  bool shouldRepaint(_Timed old) => false;
}

Widget _key(MaskFilter? blur) => CustomPaint(
  painter: _Key(blur),
  child: const SizedBox(
    width: 76,
    height: 56,
    child: Text('To do', textDirection: TextDirection.ltr),
  ),
);

const _ink = Color(0xFF000000);

class _Paints extends CustomPainter {
  const _Paints(this.draw);
  final void Function(Canvas canvas) draw;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas);

  @override
  bool shouldRepaint(_Paints old) => true;
}

Future<DesignReport> _check(
  WidgetTester tester,
  Widget child, {
  int? mostOnWeb,
}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: child),
    ),
  );
  return tester.runDesignCheck(
    DesignBlurCheck(label: 'Test', mostOnWeb: mostOnWeb),
  );
}

void main() {
  for (final (sigma, told) in [
    (0.5, '0.5'),
    (0.48, '0.48'),
    (0.3, '0.3'),
    (0.333, 'about 0.3'),
    (0.04, '0.04'),
  ]) {
    testWidgets('a blur of $sigma is named, with what draws it', (
      tester,
    ) async {
      final report = await _check(
        tester,
        _key(MaskFilter.blur(BlurStyle.normal, sigma)),
      );
      expect(
        report.problems.single,
        allOf(contains('76 × 56'), contains('a blur of $told,')),
      );
    });
  }

  testWidgets('a softer one, and none at all, are not', (tester) async {
    for (final blur in const [
      null,
      MaskFilter.blur(BlurStyle.normal, 0),
      MaskFilter.blur(BlurStyle.normal, 0.51),
      MaskFilter.blur(BlurStyle.normal, 0.6),
      MaskFilter.blur(BlurStyle.normal, 12),
    ]) {
      expect(await _check(tester, _key(blur)), hasNoDesignProblems);
    }
  });

  testWidgets('what a browser blurs is counted when asked', (tester) async {
    const soft = MaskFilter.blur(BlurStyle.normal, 3);
    Widget drawn(void Function(Canvas canvas) paint) =>
        CustomPaint(painter: _Paints(paint), size: const Size(80, 60));
    RRect box(double width, double height, double radius) =>
        RRect.fromRectXY(Rect.fromLTWH(0, 0, width, height), radius, radius);
    final paint = Paint()..maskFilter = soft;
    const once = 'has to compile programs', again = 'in every frame';
    for (final (what, cost) in <(void Function(Canvas), String?)>[
      // Blurred once, or in one go: but its programs are still to be made.
      (
        (canvas) => canvas.drawRect(const Rect.fromLTWH(0, 0, 4, 4), paint),
        once,
      ),
      ((canvas) => canvas.drawCircle(const Offset(9, 9), 4, paint), once),
      ((canvas) => canvas.drawRRect(box(20, 20, 10), paint), once),
      ((canvas) => canvas.drawRRect(box(80, 60, 8), paint), once),
      ((canvas) => canvas.drawRRect(box(80, 60, 8), Paint()), null),
      (
        (canvas) =>
            paintSoftShadow(canvas, box(60, 20, 10), color: _ink, sigma: 3),
        null,
      ),
      // A pill, a key, corners that differ, a line, any other outline.
      ((canvas) => canvas.drawRRect(box(60, 20, 10), paint), again),
      ((canvas) => canvas.drawRRect(box(24, 24, 6), paint), again),
      (
        (canvas) => canvas.drawRRect(
          RRect.fromLTRBAndCorners(
            0,
            0,
            80,
            60,
            topLeft: const Radius.circular(8),
          ),
          paint,
        ),
        again,
      ),
      (
        (canvas) => canvas.drawRRect(
          box(80, 60, 8),
          Paint()
            ..maskFilter = soft
            ..style = PaintingStyle.stroke,
        ),
        again,
      ),
      (
        (canvas) => canvas.drawPath(
          Path()..addRect(Offset.zero & const Size(80, 60)),
          paint,
        ),
        again,
      ),
    ]) {
      expect(await _check(tester, drawn(what)), hasNoDesignProblems);
      final report = await _check(tester, drawn(what), mostOnWeb: 0);
      expect(report.problems, hasLength(cost == null ? 0 : 1));
      if (cost != null) {
        expect(report.problems.single, contains(cost));
        expect(report.problems.single, contains('paintSoftShadow'));
        expect(
          await _check(tester, drawn(what), mostOnWeb: 1),
          hasNoDesignProblems,
        );
      }
    }
  });

  testWidgets('the shadow of a shape is counted', (tester) async {
    Widget cast(Decoration decoration) => DecoratedBox(
      decoration: decoration,
      child: const SizedBox(width: 80, height: 60),
    );
    const shape = BeveledRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );
    const shadows = [BoxShadow(blurRadius: 18)];
    final report = await _check(
      tester,
      cast(const ShapeDecoration(shape: shape, shadows: shadows)),
      mostOnWeb: 0,
    );
    expect(report.problems.single, contains('an outline that is no round box'));
    expect(
      await _check(
        tester,
        cast(const RawShapeDecoration(shape: shape, shadows: shadows)),
        mostOnWeb: 0,
      ),
      hasNoDesignProblems,
    );
  });

  testWidgets('a net of points made again wherever it is painted is named', (
    tester,
  ) async {
    Widget list(Widget child) => Padding(
      padding: const EdgeInsets.only(top: 60),
      child: SizedBox(width: 60, height: 40, child: child),
    );
    expect(
      await _check(
        tester,
        list(
          const DecoratedBox(
            decoration: RawBoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              boxShadow: [BoxShadow(blurRadius: 7)],
            ),
          ),
        ),
        mostOnWeb: 0,
      ),
      hasNoDesignProblems,
    );
    final made = list(
      CustomPaint(
        painter: _Paints((canvas) {
          final net = Vertices(VertexMode.triangles, const [
            Offset.zero,
            Offset(9, 0),
            Offset(0, 9),
          ]);
          canvas.drawVertices(net, BlendMode.dst, Paint());
          net.dispose();
        }),
      ),
    );
    final report = await _check(tester, made, mostOnWeb: 3);
    expect(report.problems.single, contains('a net of points anew'));
    expect(await _check(tester, made), hasNoDesignProblems);
  });

  testWidgets('a box shadow is never one, however slight', (tester) async {
    final report = await _check(
      tester,
      const DecoratedBox(
        decoration: BoxDecoration(
          color: Color(0xFFFFFFFF),
          boxShadow: [BoxShadow(blurRadius: 0.1), BoxShadow(spreadRadius: 1)],
        ),
        child: SizedBox(width: 80, height: 40),
      ),
    );
    expect(report, hasNoDesignProblems);
  });

  testWidgets('it is found in a list, under a clip and in a layer of its own, '
      'and the screen stays as it was', (tester) async {
    final link = LayerLink();
    const fine = MaskFilter.blur(BlurStyle.outer, 0.5);
    final report = await _check(
      tester,
      ListView(
        children: [
          const SizedBox(height: 30),
          RepaintBoundary(child: Opacity(opacity: 0.5, child: _key(fine))),
          Transform.scale(
            scale: 0.9,
            child: ClipRRect(child: Align(child: _key(fine))),
          ),
          CompositedTransformTarget(link: link, child: _key(null)),
          CompositedTransformFollower(link: link, child: const Text('Follows')),
        ],
      ),
    );
    expect(report.problems, hasLength(2));
    final before = tester.getRect(find.text('Follows'));
    await tester.pumpWidget(tester.widget(find.byType(Directionality).first));
    tester.binding.scheduleForcedFrame();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.text('Follows')), before);
  });

  testWidgets('it reads what a filter, a wheel and the time stand over', (
    tester,
  ) async {
    const fine = MaskFilter.blur(BlurStyle.normal, 0.5);
    final report = await _check(
      tester,
      Column(
        children: [
          ColorFiltered(
            colorFilter: const ColorFilter.mode(
              Color(0xFF336699),
              BlendMode.color,
            ),
            child: _key(fine),
          ),
          SizedBox(
            height: 200,
            child: ListWheelScrollView(
              itemExtent: 60,
              overAndUnderCenterOpacity: 0.5,
              children: [for (var i = 0; i < 3; i++) _key(fine)],
            ),
          ),
          CustomPaint(painter: const _Timed(), child: _key(fine)),
        ],
      ),
    );
    // One of each wheel's items is in its middle, the others beside it.
    expect(report.problems.length, greaterThanOrEqualTo(4));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('given a part, it reads that part alone', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            KeyedSubtree(key: const Key('fine'), child: _key(null)),
            _key(const MaskFilter.blur(BlurStyle.normal, 0.5)),
          ],
        ),
      ),
    );
    const check = DesignBlurCheck(label: 'Test');
    expect(
      await tester.runDesignCheck(check, at: find.byKey(const Key('fine'))),
      hasNoDesignProblems,
    );
    expect((await tester.runDesignCheck(check)).problems, hasLength(1));
  });
}
