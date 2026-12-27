// Pixel Art's own figures, in a language with digits of its own.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => PixelApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: pixelLoadFonts,
    parts: {
      'one-time code': () => const PixelOtpField(labelText: 'Code'),
      'line chart': () => const PixelLineChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          PixelChartSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'area chart': () => const PixelAreaChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          PixelChartSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'bar chart': () => const PixelBarChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          PixelChartSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'scatter chart': () => const PixelScatterChart(
        series: [
          PixelScatterSeries('Photos', [(1, 1), (2, 3), (3, 2)]),
        ],
        semanticLabel: 'Storage',
      ),
      'donut chart': () => const PixelDonutChart(
        slices: [PixelChartSlice('Photos', 40), PixelChartSlice('Music', 25)],
        semanticLabel: 'Storage',
      ),
      'gauge': () => const PixelGauge(value: .4),
      'heatmap': () => const PixelHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'counter': () => const PixelCounter(value: 1284),
      'avatar group': () => const PixelAvatarGroup(
        max: 3,
        children: [
          PixelAvatar(initials: 'AD'),
          PixelAvatar(initials: 'BL'),
          PixelAvatar(initials: 'CM'),
          PixelAvatar(initials: 'DR'),
          PixelAvatar(initials: 'EY'),
          PixelAvatar(initials: 'FB'),
        ],
      ),
      'number field': () => PixelNumberField(value: 12, onChanged: (_) {}),
      'pagination': () =>
          PixelPagination(page: 2, pageCount: 12, onPageChanged: (_) {}),
      'step progress': () => const PixelStepProgress(
        steps: ['Plan', 'Build', 'Ship'],
        currentStep: 1,
      ),
      'slider': () =>
          PixelSlider(value: .4, onChanged: (_) {}, semanticLabel: 'Storage'),
      'range slider': () => PixelRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'rating': () => PixelRating(value: 3, onChanged: (_) {}),
      'meter': () => const PixelMeter(value: .4, semanticLabel: 'Storage'),
      'meter of parts': () => const PixelMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        total: 100,
        semanticLabel: 'Storage',
      ),
    },
  );
}
