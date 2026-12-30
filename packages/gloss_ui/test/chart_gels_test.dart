// An app's own gel reaches every chart: the scatter chart and the heatmap kept four gels of their own, so a series was
// violet in a bar chart and blue in a scatter chart.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

// ignore: avoid_relative_lib_imports
import '../example/lib/presets/porcelain.dart';

const _names = ['Cats', 'Dogs', 'Birds'];

/// The hues of [chart] in an app with a plum gel, at the places [at] names.
Future<List<double>> _hues(
  WidgetTester tester,
  Widget chart,
  List<Offset> Function() at,
) async => [
  for (final color in await _colors(
    tester,
    chart,
    at,
    GlossThemeData.from(gel: const Color(0xFF77417C)),
  ))
    HSLColor.fromColor(color).hue,
];

/// The colours of [chart] in an app with [theme], at the places [at] names.
Future<List<Color>> _colors(
  WidgetTester tester,
  Widget chart,
  List<Offset> Function() at,
  GlossThemeData theme,
) async {
  await tester.pumpWidget(
    GlossApp(
      theme: theme,
      darkTheme: theme,
      brightness: theme.colors.brightness,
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
        return Color.fromARGB(
          255,
          bytes.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
        );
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

  // Next to nothing of a deep accent colour shows on a dark chart.
  double contrast(Color a, Color b) {
    final x = a.computeLuminance(), y = b.computeLuminance();
    return (x > y ? x + .05 : y + .05) / (x > y ? y + .05 : x + .05);
  }

  bool sameHue(Color a, Color b) =>
      (HSLColor.fromColor(a).hue - HSLColor.fromColor(b).hue).abs() < 12;

  final pets = _names.take(2);
  const values = [
    [3.0, 4.0],
    [4.0, 3.0],
  ];
  final charts = <String, Widget>{
    'scatter': GlossScatter(
      semanticLabel: 'Pets',
      series: [
        for (final (i, name) in pets.indexed)
          RawChartSeries(
            label: name,
            points: [RawChartPoint(i.toDouble(), 2), RawChartPoint(i + 2, 3)],
          ),
      ],
    ),
    'line': GlossLineChart(
      semanticLabel: 'Pets',
      labels: const ['2025', '2026'],
      series: [
        for (final (i, name) in pets.indexed) GlossSeries(name, values[i]),
      ],
    ),
    'bar': GlossBarChart(
      semanticLabel: 'Pets',
      labels: const ['2025', '2026'],
      series: [
        for (final (i, name) in pets.indexed) GlossSeries(name, values[i]),
      ],
    ),
  };
  // Not Matte: its second colour is a lime, lighter than any accent.
  for (final edition in const [
    PorcelainEdition.jade,
    PorcelainEdition.toybox,
    PorcelainEdition.instrument,
  ]) {
    final theme = porcelainEdition(edition, Brightness.dark);
    for (final MapEntry(key: kind, value: chart) in charts.entries) {
      testWidgets('dark mode, ${edition.name}: the first series of a $kind '
          'chart stands out as the second does', (tester) async {
        final all = await _colors(tester, chart, () {
          final plot = tester.getRect(find.byWidget(chart));
          return [
            for (final name in pets)
              tester.getRect(find.text(name)).centerLeft -
                  const Offset(GlossSpacing.small + 6, 0),
            for (var y = plot.top; y < plot.top + 200; y++)
              for (var x = plot.left; x < plot.right; x++) Offset(x, y),
          ];
        }, theme);
        final [first, second, ...plot] = all;
        double off(Color color) => contrast(color, theme.colors.well);
        expect(off(first), greaterThan(off(second) * .9));
        // In the chart as in its legend.
        expect(
          plot.any(
            (color) => sameHue(color, first) && off(color) > off(second) * .9,
          ),
          isTrue,
        );
      });
    }

    testWidgets('dark mode, ${edition.name}: a sparkline stands out', (
      tester,
    ) async {
      const line = GlossSparkline(values: [1, 2, 3], semanticLabel: 'Visits');
      final [point] = await _colors(tester, const Center(child: line), () {
        final all = tester.getRect(find.byWidget(line));
        return [
          all.topRight + const Offset(-GlossSpacing.tight, GlossSpacing.tight),
        ];
      }, theme);
      expect(contrast(point, theme.colors.page), greaterThan(6));
    });
  }
}
