// Hologram's own figures, in a language with digits of its own.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => HologramApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: hologramLoadFonts,
    parts: {
      'one-time code': () => const HologramOtpField(labelText: 'Code'),
      'line chart': () => const HologramLineChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          HologramChartSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'area chart': () => const HologramAreaChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          HologramChartSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'bar chart': () => const HologramBarChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          HologramChartSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'scatter chart': () => const HologramScatterChart(
        series: [
          HologramScatterSeries('Photos', [(1, 1), (2, 3), (3, 2)]),
        ],
        semanticLabel: 'Storage',
      ),
      'donut chart': () => const HologramDonutChart(
        slices: [
          HologramChartSlice('Photos', 40),
          HologramChartSlice('Music', 25),
        ],
        semanticLabel: 'Storage',
      ),
      'gauge': () => const HologramGauge(value: .4),
      'heatmap': () => const HologramHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'range slider': () => HologramRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'rating': () => HologramRating(value: 3, onChanged: (_) {}),
      'meter': () => const HologramMeter(value: .4, semanticLabel: 'Storage'),
      'meter of parts': () => const HologramMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        total: 100,
        semanticLabel: 'Storage',
      ),
      'avatar group': () => const HologramAvatarGroup(
        max: 3,
        children: [
          HologramAvatar(initials: 'AD'),
          HologramAvatar(initials: 'BL'),
          HologramAvatar(initials: 'CM'),
          HologramAvatar(initials: 'DR'),
          HologramAvatar(initials: 'EY'),
          HologramAvatar(initials: 'FB'),
        ],
      ),
      'number field': () => HologramNumberField(value: 12, onChanged: (_) {}),
      'slider': () => HologramSlider(
        value: .4,
        onChanged: (_) {},
        semanticLabel: 'Storage',
      ),
      'pagination': () =>
          HologramPagination(page: 2, pageCount: 12, onPageChanged: (_) {}),
      'step progress': () => const HologramStepProgress(
        steps: ['Plan', 'Build', 'Ship'],
        currentStep: 1,
      ),
      'counter': () => const HologramCounter(value: 1284),
    },
  );
}
