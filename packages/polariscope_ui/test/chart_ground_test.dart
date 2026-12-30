// The points of a chart are cut free of its line down to what the chart stands on: on a card they had a rim in the
// page's colour.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

/// How many pixels of [chart], standing on a panel of the app's own, have the page's colour.
Future<int> _inPageColour(WidgetTester tester, Widget chart) async {
  await tester.pumpWidget(
    PolariscopeApp(
      home: RepaintBoundary(
        key: const ValueKey('all'),
        child: Builder(
          builder: (context) => ColoredBox(
            color: PolariscopeTheme.of(context).colors.stage,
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
  testWidgets('the points are cut free of their line', (tester) async {
    expect(
      await _inPageColour(
        tester,
        const PolariscopeCard(
          child: PolariscopeLineChart(
            semanticLabel: 'Balance',
            categories: ['1', '2', '3', '4'],
            series: [
              PolariscopeChartSeries(
                label: 'Balance',
                points: [
                  PolariscopeChartPoint(0, 90),
                  PolariscopeChartPoint(1, 100),
                  PolariscopeChartPoint(2, 94),
                  PolariscopeChartPoint(3, 106),
                ],
              ),
            ],
          ),
        ),
      ),
      0,
    );
  });
}
