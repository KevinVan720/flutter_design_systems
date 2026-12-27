// Minimal's own figures, in a language with digits of its own.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => MinimalApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: minimalLoadFonts,
    parts: {
      'one-time code': () => const MinimalInputOtp(labelText: 'Code'),
      'avatar group': () => const MinimalAvatarGroup([
        'Ana Diaz',
        'Ben Lund',
        'Cleo Maas',
        'Dov Reed',
        'Eli Young',
        'Fay Brook',
      ], max: 3),
      'badge': () => const MinimalBadge(count: 12, child: Text('Mail')),
      'bar chart': () =>
          const MinimalBarChart([1, 3, 2], labels: ['Mon', 'Tue', 'Wed']),
      'counter': () => const MinimalCounter(1284),
      'circular progress indicator': () =>
          const MinimalCircularProgressIndicator(
            value: .4,
            semanticLabel: 'Storage',
          ),
      'meter': () => const MinimalMeter(label: Text('Storage'), value: .4),
      'meter of parts': () => const MinimalMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
      ),
      'heatmap grid': () => const MinimalHeatmap.grid(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'gauge': () => const MinimalGauge(value: .4),
      'scatter chart': () => const MinimalScatterChart(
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
      'pagination': () =>
          MinimalPagination(page: 2, pageCount: 12, onPageChanged: (_) {}),
      'step progress': () => const MinimalStepProgress(
        steps: ['Plan', 'Build', 'Ship'],
        current: 1,
      ),
      'linear progress indicator': () => const MinimalLinearProgressIndicator(
        value: .4,
        semanticLabel: 'Storage',
      ),
      'range slider': () => MinimalRangeSlider(
        label: const Text('Storage'),
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'rating': () => MinimalRating(value: 3, onChanged: (_) {}),
      'segment bar': () =>
          const MinimalSegmentBar(value: 3, total: 8, showPercent: true),
      'line chart': () => const MinimalLineChart(
        series: [
          MinimalChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'area chart': () => const MinimalAreaChart(
        series: [
          MinimalChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'pie chart': () => const MinimalPieChart(
        slices: [
          MinimalChartSlice('Photos', 40),
          MinimalChartSlice('Music', 25),
        ],
      ),
      'slider': () => MinimalSlider(value: .4, onChanged: (_) {}),
      'number field': () =>
          MinimalNumberField(value: 12, min: 0, max: 99, onChanged: (_) {}),
      'file upload': () => MinimalFileUpload(
        title: 'Files',
        onBrowse: () {},
        files: const [
          MinimalUploadFile(name: 'notes.txt', bytes: 2400000),
          MinimalUploadFile(name: 'song.mp', bytes: 2400000, progress: .4),
        ],
      ),
    },
  );
}
