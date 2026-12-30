// Whatever a chart cuts free of its lines and slices shows what the chart stands on, also on a colour of the app's own,
// where it was the page's colour before.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

/// How many pixels of [chart], standing on a panel of the app's own, have the page's colour, after a tap on it if [tap].
Future<int> _inPageColour(
  WidgetTester tester,
  Widget chart, {
  bool tap = false,
}) async {
  await tester.pumpWidget(
    ExpressiveApp(
      home: RepaintBoundary(
        key: const ValueKey('all'),
        child: Builder(
          builder: (context) => ColoredBox(
            color: context.expressiveTheme.colors.surface,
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
  if (tap) {
    final finger = await tester.startGesture(
      panel.topLeft + Offset(panel.width * 0.6, panel.height * 0.45),
    );
    await tester.pump(const Duration(milliseconds: 60));
    await finger.up();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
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
  testWidgets('a picked point is cut free of its line', (tester) async {
    expect(
      await _inPageColour(
        tester,
        const ExpressiveAreaChart(
          points: [
            ExpressiveChartPoint('Day 1', 90),
            ExpressiveChartPoint('Day 2', 100),
            ExpressiveChartPoint('Day 3', 94),
            ExpressiveChartPoint('Day 4', 106),
          ],
        ),
        tap: true,
      ),
      0,
    );
  });

  testWidgets('a picked mark is cut free of the others', (tester) async {
    expect(
      await _inPageColour(
        tester,
        const ExpressiveScatterChart(
          semanticLabel: 'Balance',
          series: [
            RawChartSeries(
              label: 'Balance',
              points: [
                RawChartPoint(0, 90),
                RawChartPoint(1, 100),
                RawChartPoint(2, 94),
                RawChartPoint(3, 106),
              ],
            ),
          ],
        ),
        tap: true,
      ),
      0,
    );
  });
}
