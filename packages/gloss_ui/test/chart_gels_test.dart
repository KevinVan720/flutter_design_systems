// An app's own gel reaches every chart: the scatter chart and the heatmap kept four gels of their own, so a series was
// violet in a bar chart and blue in a scatter chart.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

const _names = ['Cats', 'Dogs', 'Birds'];

/// The hues of [chart] in an app with a plum gel, at the places [at] names.
Future<List<double>> _hues(
  WidgetTester tester,
  Widget chart,
  List<Offset> Function() at,
) async {
  await tester.pumpWidget(
    GlossApp(
      theme: GlossThemeData.from(gel: const Color(0xFF77417C)),
      home: RepaintBoundary(
        key: const ValueKey('all'),
        child: Center(child: SizedBox(width: 400, child: chart)),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final image = (await tester.runAsync(
    () => tester
        .renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('all')))
        .toImage(),
  ))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawStraightRgba),
  ))!;
  final wide = image.width;
  image.dispose();
  return [
    for (final o in at())
      () {
        final i = (o.dy.round() * wide + o.dx.round()) * 4;
        return HSLColor.fromColor(
          Color.fromARGB(
            255,
            bytes.getUint8(i),
            bytes.getUint8(i + 1),
            bytes.getUint8(i + 2),
          ),
        ).hue;
      }(),
  ];
}

void main() {
  testWidgets('a scatter chart and a heatmap take the gels of the bars', (
    tester,
  ) async {
    // The marks of a legend stand before its names.
    List<Offset> marks() => [
      for (final name in _names)
        tester.getRect(find.text(name)).centerLeft -
            const Offset(GlossSpacing.small + 6, 0),
    ];
    final bars = await _hues(
      tester,
      GlossBarChart(
        semanticLabel: 'Pets',
        labels: const ['2025', '2026'],
        series: [
          for (final name in _names) GlossSeries(name, const [3, 4]),
        ],
      ),
      marks,
    );
    final points = await _hues(
      tester,
      GlossScatter(
        semanticLabel: 'Pets',
        series: [
          for (final (i, name) in _names.indexed)
            RawChartSeries(
              label: name,
              points: [RawChartPoint(i.toDouble(), 2), RawChartPoint(i + 1, 3)],
            ),
        ],
      ),
      marks,
    );
    for (final (i, hue) in points.indexed) {
      expect(hue, closeTo(bars[i], 12), reason: _names[i]);
    }

    // Below nought a heatmap goes toward the set's second gel.
    final cells = await _hues(
      tester,
      const GlossHeatmap(
        semanticLabel: 'Change',
        rowLabels: ['Mon'],
        columnLabels: ['1', '2', '3'],
        values: [
          [-4, 0, 4],
        ],
        showLegend: false,
      ),
      () {
        final all = tester.getRect(find.byType(GlossHeatmap));
        return [all.topLeft + Offset(all.width * 0.3, all.height * 0.4)];
      },
    );
    expect(cells.single, closeTo(bars[1], 12));
  });
}
