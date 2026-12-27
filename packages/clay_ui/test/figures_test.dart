// Clay's own figures, in a language with digits of its own.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => ClayApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: clayLoadFonts,
    parts: {
      'one-time code': () => const ClayOtpField(semanticLabel: 'Code'),
      'line chart': () => const ClayLineChart(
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
      'area chart': () => const ClayAreaChart(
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
      'bar chart': () => const ClayBarChart(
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
      'pie chart': () => const ClayPieChart(
        slices: [
          RawPieSlice(label: 'Photos', value: 40),
          RawPieSlice(label: 'Music', value: 25),
        ],
        semanticLabel: 'Storage',
      ),
      'sparkline': () =>
          const ClaySparkline(values: [1, 3, 2], semanticLabel: 'Storage'),
      'gauge': () => const ClayGauge(value: .4),
      'heatmap': () => const ClayHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'counter': () => const ClayCounter(value: 1284),
      'avatar group': () => const ClayAvatarGroup(
        avatars: [
          ClayAvatar(name: 'Ana Diaz'),
          ClayAvatar(name: 'Ben Lund'),
          ClayAvatar(name: 'Cleo Maas'),
          ClayAvatar(name: 'Dov Reed'),
          ClayAvatar(name: 'Eli Young'),
          ClayAvatar(name: 'Fay Brook'),
        ],
        max: 3,
      ),
      'badge': () => const ClayBadge(count: 12),
      'meter': () => const ClayMeter(value: .4, label: Text('Storage')),
      'meter of parts': () => const ClayMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
      ),
      'number field': () => ClayNumberField(value: 12, onChanged: (_) {}),
      'progress bar': () =>
          const ClayProgressBar(value: .4, semanticLabel: 'Storage'),
      'progress ring': () =>
          const ClayProgressRing(value: .4, semanticLabel: 'Storage'),
      'slider': () =>
          ClaySlider(value: .4, onChanged: (_) {}, semanticLabel: 'Storage'),
      'range slider': () => ClayRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'rating': () => ClayRating(value: 3, onChanged: (_) {}),
      'pagination': () =>
          ClayPagination(page: 2, pageCount: 12, onPageChanged: (_) {}),
      'step progress': () => const ClayStepProgress(
        steps: ['Plan', 'Build', 'Ship'],
        currentStep: 1,
      ),
    },
  );
}
