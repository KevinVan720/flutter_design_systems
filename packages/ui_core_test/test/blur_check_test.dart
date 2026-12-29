// DesignBlurCheck: a blur of half a pixel or less is named wherever it is
// painted, and nothing else is.
library;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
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

Future<DesignReport> _check(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: child),
    ),
  );
  return tester.runDesignCheck(const DesignBlurCheck(label: 'Test'));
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
