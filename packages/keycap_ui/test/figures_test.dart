// Keycap's own figures, in a language with digits of its own.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => KeycapApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: keycapLoadFonts,
    parts: {
      'one-time code': () => const KeycapOtpField(semanticLabel: 'Code'),
      'line chart': () => const KeycapLineChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          KeycapChartSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'area chart': () => const KeycapAreaChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          KeycapChartSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'bar chart': () => const KeycapBarChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          KeycapChartSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'donut chart': () => const KeycapDonutChart(
        slices: [('Photos', 40), ('Music', 25)],
        semanticLabel: 'Storage',
      ),
      'gauge': () => const KeycapGauge(value: .4),
      'heatmap': () => const KeycapHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'scatter chart': () => const KeycapScatterChart(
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
      'counter': () => const KeycapCounter(value: 1284),
      'avatar group': () => const KeycapAvatarGroup(
        names: [
          'Ana Diaz',
          'Ben Lund',
          'Cleo Maas',
          'Dov Reed',
          'Eli Young',
          'Fay Brook',
        ],
        max: 3,
      ),
      'badge': () => const KeycapBadge(count: 12),
      'progress bar': () =>
          const KeycapProgressBar(value: .4, semanticLabel: 'Storage'),
      'spinner': () => const KeycapSpinner(value: .4, semanticLabel: 'Storage'),
      'meter': () => const KeycapMeter(
        label: Text('Storage'),
        value: .4,
        semanticLabel: 'Storage',
      ),
      'meter of parts': () => const KeycapMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
        semanticLabel: 'Storage',
      ),
      'stepper': () => KeycapStepper(value: 12, onChanged: (_) {}),
      'slider': () =>
          KeycapSlider(value: .4, onChanged: (_) {}, semanticLabel: 'Storage'),
      'range slider': () => KeycapRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'rating': () => KeycapRating(value: 3, onChanged: (_) {}),
      'pagination': () =>
          KeycapPagination(page: 2, pageCount: 12, onPageChanged: (_) {}),
      'step progress': () => const KeycapStepProgress(
        steps: [Text('Plan'), Text('Build'), Text('Ship')],
        currentStep: 1,
      ),
    },
  );
}
