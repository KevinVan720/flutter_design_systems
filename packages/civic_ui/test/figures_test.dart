// Civic's own figures, in a language with digits of its own.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => CivicApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: civicLoadFonts,
    parts: {
      'one-time code': () => const CivicCodeField(labelText: 'Code'),
      'avatar group': () => const CivicAvatarGroup(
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
      'badge': () =>
          const CivicBadge(count: 12, noun: 'Storage', nouns: 'Storage'),
      'line chart': () => const CivicLineChart(
        title: Text('Storage'),
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          CivicChartSeries('Photos', [1, 3, 2]),
        ],
      ),
      'area chart': () => const CivicAreaChart(
        title: Text('Storage'),
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          CivicChartSeries('Photos', [1, 3, 2]),
        ],
      ),
      'bar chart': () => const CivicBarChart(
        title: Text('Storage'),
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          CivicChartSeries('Photos', [1, 3, 2]),
        ],
      ),
      'sparkline': () =>
          const CivicSparkline(label: 'Storage', values: [1, 3, 2]),
      'pie chart': () => const CivicPieChart(
        title: Text('Storage'),
        slices: [CivicPieSlice('Photos', 40), CivicPieSlice('Music', 25)],
      ),
      'counter': () => const CivicCounter(value: 1284),
      'gauge': () => const CivicGauge(value: .4),
      'heatmap': () => const CivicHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'meter': () =>
          const CivicMeter(label: Text('Storage'), value: 40, max: 100),
      'meter of parts': () => const CivicMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
        semanticLabel: 'Storage',
      ),
      'number field': () => CivicNumberField(value: 12, onChanged: (_) {}),
      'pagination': () => CivicPagination(
        pageCount: 12,
        selectedIndex: 2,
        onPageChanged: (_) {},
      ),
      'progress bar': () =>
          const CivicProgressBar(label: Text('Storage'), value: .4),
      'rating': () => CivicRating(value: 3, onChanged: (_) {}),
      'slider': () =>
          CivicSlider(value: .4, onChanged: (_) {}, showLimits: true),
      'range slider': () => CivicRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
        showLimits: true,
      ),
    },
  );
}
