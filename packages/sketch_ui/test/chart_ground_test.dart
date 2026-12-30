// Whatever a chart cuts free of its lines and slices shows what the chart stands on, also on a colour of the app's own,
// where it was the page's colour before.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPieSlice;

/// How many pixels of [chart], standing on a panel of the app's own, have the page's colour, after a tap on it if [tap].
Future<int> _inPageColour(
  WidgetTester tester,
  Widget chart, {
  bool tap = false,
}) async {
  await tester.pumpWidget(
    SketchApp(
      home: RepaintBoundary(
        key: const ValueKey('all'),
        child: Builder(
          builder: (context) => ColoredBox(
            color: SketchTheme.of(context).colors.paper,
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
  testWidgets('the rings of the points are open', (tester) async {
    expect(
      await _inPageColour(
        tester,
        const SketchLineChart(
          semanticLabel: 'Balance',
          categories: ['1', '2', '3', '4'],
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

  testWidgets('the hatching of a slice stands on the bare ground', (
    tester,
  ) async {
    expect(
      await _inPageColour(
        tester,
        const SketchPieChart(
          semanticLabel: 'Budget',
          slices: [
            RawPieSlice(label: 'Supplies', value: 50),
            RawPieSlice(label: 'Travel', value: 30),
            RawPieSlice(label: 'Fees', value: 20),
          ],
        ),
      ),
      0,
    );
  });
}
