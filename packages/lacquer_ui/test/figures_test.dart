// Lacquer's own figures, in a language with digits of its own.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => LacquerApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: lacquerLoadFonts,
    parts: {
      'one-time code': () => const LacquerOtpField(semanticLabel: 'Code'),
      'line chart': () => const LacquerLineChart(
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
      'area chart': () => const LacquerAreaChart(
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
      'bar chart': () => const LacquerBarChart(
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
      'pie chart': () => const LacquerPieChart(
        slices: [
          RawPieSlice(label: 'Photos', value: 40),
          RawPieSlice(label: 'Music', value: 25),
        ],
        semanticLabel: 'Storage',
      ),
      'sparkline': () =>
          const LacquerSparkline(values: [1, 3, 2], semanticLabel: 'Storage'),
      'gauge': () => const LacquerGauge(value: .4),
      'heatmap': () => const LacquerHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'scatter chart': () => const LacquerScatterChart(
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
      'avatar group': () => const LacquerAvatarGroup(
        avatars: [
          LacquerAvatar(name: 'Ana Diaz'),
          LacquerAvatar(name: 'Ben Lund'),
          LacquerAvatar(name: 'Cleo Maas'),
          LacquerAvatar(name: 'Dov Reed'),
          LacquerAvatar(name: 'Eli Young'),
          LacquerAvatar(name: 'Fay Brook'),
        ],
        max: 3,
      ),
      'badge': () => const LacquerBadge(count: 12),
      'meter': () => const LacquerMeter(value: .4, label: Text('Storage')),
      'meter of parts': () => const LacquerMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
      ),
      'number field': () => LacquerNumberField(value: 12, onChanged: (_) {}),
      'spinner': () =>
          const LacquerSpinner(value: .4, semanticLabel: 'Storage'),
      'rating': () => LacquerRating(value: 3, onChanged: (_) {}),
      'slider': () =>
          LacquerSlider(value: .4, onChanged: (_) {}, semanticLabel: 'Storage'),
      'range slider': () => LacquerRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'progress bar': () =>
          const LacquerProgressBar(value: .4, semanticLabel: 'Storage'),
      'pagination': () =>
          LacquerPagination(page: 2, pageCount: 12, onPageChanged: (_) {}),
      'step progress': () => const LacquerStepProgress(
        steps: [Text('Plan'), Text('Build'), Text('Ship')],
        currentStep: 1,
      ),
      'counter': () => const LacquerCounter(value: 1284),
    },
  );
}
