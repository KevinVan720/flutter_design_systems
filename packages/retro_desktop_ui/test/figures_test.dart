// Retro Desktop's own figures, in a language with digits of its own.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => RetroDesktopApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: retroDesktopLoadFonts,
    parts: {
      'one-time code': () => const RetroDesktopInputOtp(labelText: 'Code'),
      'linear progress indicator': () =>
          const RetroDesktopLinearProgressIndicator(
            value: .4,
            label: Text('Storage'),
          ),
      'number field': () =>
          RetroDesktopNumberField(value: 12, onChanged: (_) {}),
      'meter': () => const RetroDesktopMeter(label: Text('Storage'), value: .4),
      'meter of parts': () => const RetroDesktopMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
      ),
      'badge': () => const RetroDesktopBadge(12),
      'circular progress indicator': () =>
          const RetroDesktopCircularProgressIndicator(
            value: .4,
            semanticLabel: 'Storage',
          ),
      'step progress': () => const RetroDesktopStepProgress(
        count: 5,
        currentStep: 1,
        name: 'Storage',
      ),
      'slider': () => RetroDesktopSlider(
        label: const Text('Storage'),
        value: .4,
        onChanged: (_) {},
      ),
      'chart': () => const RetroDesktopChart(
        semanticLabel: 'Storage',
        series: [
          RetroDesktopChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'sparkline': () => const RetroDesktopSparkline(
        semanticLabel: 'Storage',
        values: [1, 3, 2],
      ),
      'gauge': () => const RetroDesktopGauge(value: .4),
      'heatmap': () => const RetroDesktopHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'scatter chart': () => const RetroDesktopScatterChart(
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
          RetroDesktopPagination(count: 12, page: 2, onChanged: (_) {}),
      'rating': () => RetroDesktopRating(
        semanticLabel: 'Storage',
        value: 3,
        onChanged: (_) {},
      ),
      'line chart': () => const RetroDesktopLineChart(
        semanticLabel: 'Storage',
        series: [
          RetroDesktopChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'bar chart': () => const RetroDesktopBarChart(
        semanticLabel: 'Storage',
        series: [
          RetroDesktopChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'area chart': () => const RetroDesktopAreaChart(
        semanticLabel: 'Storage',
        series: [
          RetroDesktopChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'pie chart': () => const RetroDesktopPieChart(
        semanticLabel: 'Storage',
        series: [
          RetroDesktopChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'range slider': () => RetroDesktopRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'counter': () => const RetroDesktopCounter(value: 1284),
    },
  );
}
