// Carbon's own figures, in a language with digits of its own.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => CarbonApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: carbonLoadFonts,
    parts: {
      'one-time code': () => const CarbonOtpField(semanticLabel: 'Code'),
      'line chart': () => const CarbonLineChart(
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
      'area chart': () => const CarbonAreaChart(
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
      'bar chart': () => const CarbonBarChart(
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
      'pie chart': () => const CarbonPieChart(
        slices: [
          RawPieSlice(label: 'Photos', value: 40),
          RawPieSlice(label: 'Music', value: 25),
        ],
        semanticLabel: 'Storage',
      ),
      'sparkline': () =>
          const CarbonSparkline(values: [1, 3, 2], semanticLabel: 'Storage'),
      'counter': () => const CarbonCounter(value: 1284),
      'spinner': () => const CarbonSpinner(value: .4, semanticLabel: 'Storage'),
      'avatar group': () => const CarbonAvatarGroup(
        avatars: [
          CarbonAvatar(name: 'Ana Diaz'),
          CarbonAvatar(name: 'Ben Lund'),
          CarbonAvatar(name: 'Cleo Maas'),
          CarbonAvatar(name: 'Dov Reed'),
          CarbonAvatar(name: 'Eli Young'),
          CarbonAvatar(name: 'Fay Brook'),
        ],
        max: 3,
      ),
      'badge': () => const CarbonBadge(count: 12),
      'meter': () => const CarbonMeter(
        value: .4,
        label: Text('Storage'),
        semanticLabel: 'Storage',
      ),
      'meter of parts': () => const CarbonMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
        semanticLabel: 'Storage',
      ),
      'number field': () => CarbonNumberField(value: 12, onChanged: (_) {}),
      'progress bar': () =>
          const CarbonProgressBar(value: .4, semanticLabel: 'Storage'),
      'gauge': () => const CarbonGauge(value: .4),
      'heatmap': () => const CarbonHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'rating': () => CarbonRating(value: 3, onChanged: (_) {}),
      'slider': () => CarbonSlider(
        value: .4,
        onChanged: (_) {},
        showRange: true,
        showInput: true,
        semanticLabel: 'Storage',
      ),
      'range slider': () => CarbonRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
        showRange: true,
        showInput: true,
      ),
      'pagination': () =>
          CarbonPagination(page: 2, pageCount: 12, onPageChanged: (_) {}),
      'step progress': () => const CarbonStepProgress(
        steps: [Text('Plan'), Text('Build'), Text('Ship')],
        currentStep: 1,
      ),
    },
  );
}
