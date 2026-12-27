// Sketch's own figures, in a language with digits of its own.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => SketchApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: sketchLoadFonts,
    parts: {
      'one-time code': () => const SketchOtpField(semanticLabel: 'Code'),
      'line chart': () => const SketchLineChart(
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
        categories: ['Mon', 'Tue', 'Wed'],
      ),
      'area chart': () => const SketchAreaChart(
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
        categories: ['Mon', 'Tue', 'Wed'],
      ),
      'bar chart': () => const SketchBarChart(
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
        categories: ['Mon', 'Tue', 'Wed'],
        semanticLabel: 'Storage',
      ),
      'pie chart': () => const SketchPieChart(
        slices: [
          RawPieSlice(label: 'Photos', value: 40),
          RawPieSlice(label: 'Music', value: 25),
        ],
        semanticLabel: 'Storage',
      ),
      'sparkline': () =>
          const SketchSparkline(values: [1, 3, 2], semanticLabel: 'Storage'),
      'gauge': () => const SketchGauge(value: .4),
      'heatmap': () => const SketchHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'scatter chart': () => const SketchScatterChart(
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
      'counter': () => const SketchCounter(value: 1284),
      'spinner': () => const SketchSpinner(value: .4, semanticLabel: 'Storage'),
      'avatar group': () => const SketchAvatarGroup(
        avatars: [
          SketchAvatar(name: 'Ana Diaz'),
          SketchAvatar(name: 'Ben Lund'),
          SketchAvatar(name: 'Cleo Maas'),
          SketchAvatar(name: 'Dov Reed'),
          SketchAvatar(name: 'Eli Young'),
          SketchAvatar(name: 'Fay Brook'),
        ],
        max: 3,
      ),
      'badge': () => const SketchBadge(count: 12),
      'meter': () => const SketchMeter(
        value: .4,
        label: Text('Storage'),
        semanticLabel: 'Storage',
      ),
      'meter of parts': () => const SketchMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
        semanticLabel: 'Storage',
      ),
      'number field': () => SketchNumberField(value: 12, onChanged: (_) {}),
      'progress bar': () =>
          const SketchProgressBar(value: .4, semanticLabel: 'Storage'),
      'rating': () => SketchRating(value: 3, onChanged: (_) {}),
      'slider': () =>
          SketchSlider(value: .4, onChanged: (_) {}, semanticLabel: 'Storage'),
      'range slider': () => SketchRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'pagination': () =>
          SketchPagination(page: 2, pageCount: 12, onPageChanged: (_) {}),
      'step progress': () => const SketchStepProgress(
        steps: [Text('Plan'), Text('Build'), Text('Ship')],
        currentStep: 1,
      ),
    },
  );
}
