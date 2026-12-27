// Material Expressive's own figures, in a language with digits of its own.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => ExpressiveApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: expressiveLoadFonts,
    parts: {
      'one-time code': () => const ExpressiveInputOtp(semanticLabel: 'Code'),
      'badge': () => const ExpressiveBadge.count(12),
      'chart bar': () => const ExpressiveChart.bar(
        points: [
          ExpressiveChartPoint('Mon', 1),
          ExpressiveChartPoint('Tue', 3),
          ExpressiveChartPoint('Wed', 2),
        ],
      ),
      'chart line': () => const ExpressiveChart.line(
        points: [
          ExpressiveChartPoint('Mon', 1),
          ExpressiveChartPoint('Tue', 3),
          ExpressiveChartPoint('Wed', 2),
        ],
      ),
      'chart paired': () => const ExpressiveChart.paired(
        first: ExpressiveChartSeries('Photos', [
          ExpressiveChartPoint('Mon', 1),
          ExpressiveChartPoint('Tue', 3),
        ]),
        second: ExpressiveChartSeries('Music', [
          ExpressiveChartPoint('Mon', 1),
          ExpressiveChartPoint('Tue', 3),
        ]),
      ),
      'chart donut': () => const ExpressiveChart.donut(
        points: [
          ExpressiveChartPoint('Mon', 1),
          ExpressiveChartPoint('Tue', 3),
          ExpressiveChartPoint('Wed', 2),
        ],
      ),
      'line chart': () => const ExpressiveLineChart(
        points: [
          ExpressiveChartPoint('Mon', 1),
          ExpressiveChartPoint('Tue', 3),
          ExpressiveChartPoint('Wed', 2),
        ],
      ),
      'area chart': () => const ExpressiveAreaChart(
        points: [
          ExpressiveChartPoint('Mon', 1),
          ExpressiveChartPoint('Tue', 3),
          ExpressiveChartPoint('Wed', 2),
        ],
      ),
      'bar chart': () => const ExpressiveBarChart(
        points: [
          ExpressiveChartPoint('Mon', 1),
          ExpressiveChartPoint('Tue', 3),
          ExpressiveChartPoint('Wed', 2),
        ],
      ),
      'pie chart': () => const ExpressivePieChart(
        points: [
          ExpressiveChartPoint('Mon', 1),
          ExpressiveChartPoint('Tue', 3),
          ExpressiveChartPoint('Wed', 2),
        ],
      ),
      'sparkline': () => const ExpressiveSparkline(
        points: [
          ExpressiveChartPoint('Mon', 1),
          ExpressiveChartPoint('Tue', 3),
          ExpressiveChartPoint('Wed', 2),
        ],
        semanticLabel: 'Storage',
      ),
      'gauge': () => const ExpressiveGauge(value: .4),
      'heatmap': () => const ExpressiveHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'scatter chart': () => const ExpressiveScatterChart(
        series: [
          RawChartSeries(
            label: 'Photos',
            points: [
              RawChartPoint(0, 1),
              RawChartPoint(1, 3),
              RawChartPoint(2, 2),
            ],
          ),
        ],
        semanticLabel: 'Storage',
      ),
      'counter': () =>
          const ExpressiveCounter(1284, style: TextStyle(fontSize: 20)),
      'rating': () => ExpressiveRating(value: 3, onChanged: (_) {}),
      'linear progress indicator': () =>
          const ExpressiveLinearProgressIndicator(
            value: .4,
            semanticLabel: 'Storage',
          ),
      'meter': () =>
          const ExpressiveMeter(label: Text('Storage'), value: 40, limit: 100),
      'meter of parts': () => const ExpressiveMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
        semanticLabel: 'Storage',
      ),
      'circular progress indicator': () =>
          const ExpressiveCircularProgressIndicator(
            value: .4,
            semanticLabel: 'Storage',
          ),
      'step progress': () =>
          const ExpressiveStepProgress(count: 5, currentStep: 1),
      'slider': () => ExpressiveSlider(
        value: .4,
        onChanged: (_) {},
        semanticLabel: 'Storage',
      ),
      'vertical slider': () => ExpressiveVerticalSlider(
        value: .4,
        onChanged: (_) {},
        semanticLabel: 'Storage',
      ),
      'range slider': () =>
          ExpressiveRangeSlider(start: .2, end: .6, onChanged: (_, _) {}),
      'number field': () => ExpressiveNumberField(value: 12, onChanged: (_) {}),
      'pagination': () =>
          ExpressivePagination(page: 2, pageCount: 12, onChanged: (_) {}),
      'avatar group': () => const ExpressiveAvatarGroup(
        members: [
          ExpressiveAvatarGroupMember('Ana Diaz'),
          ExpressiveAvatarGroupMember('Ben Lund'),
          ExpressiveAvatarGroupMember('Cleo Maas'),
          ExpressiveAvatarGroupMember('Dov Reed'),
          ExpressiveAvatarGroupMember('Eli Young'),
          ExpressiveAvatarGroupMember('Fay Brook'),
        ],
        max: 3,
      ),
      'stat': () => const ExpressiveStat(label: Text('Photos'), value: 1284),
    },
  );
}
