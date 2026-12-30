// Whatever a chart cuts free of its lines and slices shows what the chart stands on, also on a colour of the app's own,
// where it was the page's colour before.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

/// How many pixels of [chart], standing on a panel of the app's own, have the page's colour.
Future<int> _inPageColour(WidgetTester tester, Widget chart) async {
  await tester.pumpWidget(
    MinimalApp(
      // A card of its own colour, which nothing else on the panel has.
      customize: (theme) => theme.copyWith(
        colors: theme.colors.copyWith(card: const Color(0xFFFF00FF)),
      ),
      home: RepaintBoundary(
        key: const ValueKey('all'),
        child: Builder(
          builder: (context) => ColoredBox(
            color: context.minimalTheme.card,
            child: Center(
              child: ColoredBox(
                key: const ValueKey('panel'),
                color: const Color(0xFF1E4D3A),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(width: 340, child: chart),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final panel = tester.getRect(find.byKey(const ValueKey('panel')));
  // Not by way of a layer: a phone's browser draws one in passes of its own.
  expect(
    find.byKey(const ValueKey('panel')),
    isNot(paints..something((method, _) => method == #saveLayer)),
  );
  final image = (await tester.runAsync(
    () => tester
        .renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('all')))
        .toImage(pixelRatio: 3),
  ))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final wide = image.width;
  image.dispose();
  int at(int x, int y) => bytes.getUint32((y * wide + x) * 4);
  final page = at(1, 1);
  var seen = 0;
  for (var y = (panel.top * 3).ceil(); y < (panel.bottom * 3).floor(); y++) {
    for (var x = (panel.left * 3).ceil(); x < (panel.right * 3).floor(); x++) {
      if (at(x, y) == page) seen++;
    }
  }
  return seen;
}

void main() {
  testWidgets('a picked point is open', (tester) async {
    await tester.pumpWidget(
      const MinimalApp(
        home: Center(
          child: SizedBox(
            width: 340,
            child: MinimalLineChart(
              semanticLabel: 'Balance',
              labels: ['1', '2', '3', '4'],
              series: [
                MinimalChartSeries('Balance', [90, 100, 94, 106]),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final chart = find.byType(MinimalLineChart);
    await tester.tapAt(tester.getCenter(chart));
    await tester.pump(const Duration(milliseconds: 300));
    final canvas = TestRecordingCanvas();
    tester
        .renderObject(chart)
        .paint(TestRecordingPaintingContext(canvas), Offset.zero);
    List<Object?> of(Symbol name, int argument) => [
      for (final call in canvas.invocations)
        if (call.invocation.memberName == name)
          call.invocation.positionalArguments[argument],
    ];
    final point = of(#drawCircle, 0).first! as Offset;
    // Its ring and what the focus draws round it, and nothing in it.
    for (final (i, at) in of(#drawCircle, 0).indexed) {
      final paint = of(#drawCircle, 2)[i]! as Paint;
      if (at == point) expect(paint.style, PaintingStyle.stroke);
    }
    // The rules and the line are each kept out of it, and not by way of a layer: a
    // phone's browser draws one in passes of its own.
    final clips = of(#clipPath, 0).cast<Path>().toList();
    expect(clips, hasLength(2));
    for (final clip in clips) {
      expect(clip.contains(point), isFalse);
      expect(clip.contains(point + const Offset(0, 6)), isTrue);
    }
    expect(of(#saveLayer, 0), isEmpty);
  });

  testWidgets('the slices are parted down to the ground', (tester) async {
    expect(
      await _inPageColour(
        tester,
        const MinimalPieChart(
          semanticLabel: 'Budget',
          slices: [
            MinimalChartSlice('Supplies', 50),
            MinimalChartSlice('Travel', 30),
            MinimalChartSlice('Fees', 20),
          ],
        ),
      ),
      0,
    );
  });
}
