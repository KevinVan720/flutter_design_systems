// Whatever a chart cuts free of its lines and slices shows what the chart stands on, also on a colour of the app's own,
// where it was the page's colour before.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:civic_ui/civic_ui.dart';

/// How many pixels of [chart], standing on a panel of the app's own, have the page's colour.
Future<int> _inPageColour(
  WidgetTester tester,
  Widget chart,
) async {
  await tester.pumpWidget(
    CivicApp(
      home: RepaintBoundary(
        key: const ValueKey('all'),
        child: Builder(
          builder: (context) => ColoredBox(
            color: context.civicTheme.background,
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
  testWidgets('the marks are cut free of their line', (tester) async {
    expect(
      await _inPageColour(
        tester,
        const CivicLineChart(
          title: Text('Balance'),
          labels: ['Day 1', 'Day 2', 'Day 3', 'Day 4'],
          series: [
            CivicChartSeries('Total', [90, 100, 94, 106]),
          ],
        ),
      ),
      0,
    );
  });

  testWidgets(
    'so are those of two lines that cross, and of bars their stripes',
    (tester) async {
      const series = [
        CivicChartSeries('In', [90, 100, 94, 106]),
        CivicChartSeries('Out', [104, 99, 95, 92]),
        CivicChartSeries('Kept', [98, 97, 101, 96]),
      ];
      const labels = ['Day 1', 'Day 2', 'Day 3', 'Day 4'];
      for (final chart in const <Widget>[
        CivicLineChart(title: Text('Balance'), labels: labels, series: series),
        CivicAreaChart(title: Text('Balance'), labels: labels, series: series),
        CivicBarChart(title: Text('Balance'), labels: labels, series: series),
        CivicSparkline(values: [3, 5, 4, 7], label: 'Visits'),
      ]) {
        expect(
          await _inPageColour(tester, chart),
          0,
          reason: '${chart.runtimeType}',
        );
      }
    },
  );

  testWidgets('the slices and their stripes show the ground', (tester) async {
    expect(
      await _inPageColour(
        tester,
        const CivicPieChart(
          title: Text('Budget'),
          slices: [
            CivicPieSlice('Supplies', 50),
            CivicPieSlice('Travel', 30),
            CivicPieSlice('Fees', 20),
          ],
        ),
      ),
      0,
    );
  });

  testWidgets('the marks of a scatter chart show the ground', (tester) async {
    expect(
      await _inPageColour(
        tester,
        const CivicScatter(
          semanticLabel: 'Balance',
          series: [
            RawChartSeries(
              label: 'Balance',
              points: [
                RawChartPoint(0, 90),
                RawChartPoint(1, 100),
                RawChartPoint(2, 94),
              ],
            ),
          ],
        ),
      ),
      0,
    );
  });
}
