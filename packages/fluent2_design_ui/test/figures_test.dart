// Fluent 2's own figures, in a language with digits of its own.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => Fluent2App(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: fluent2LoadFonts,
    parts: {
      'badge': () => const Fluent2Badge(12),
      'sparkline': () =>
          const Fluent2Sparkline(values: [1, 3, 2], semanticLabel: 'Storage'),
      'line chart': () => const Fluent2LineChart(
        series: [
          Fluent2ChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'area chart': () => const Fluent2AreaChart(
        series: [
          Fluent2ChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'pie chart': () => const Fluent2PieChart(
        slices: [Fluent2PieSlice('Photos', 40), Fluent2PieSlice('Music', 25)],
      ),
      'range slider': () => Fluent2RangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
        semanticLabel: 'Storage',
      ),
      'spinner': () => const Fluent2Spinner(value: .4),
      'gauge': () => const Fluent2Gauge(value: .4),
      'heatmap': () => const Fluent2Heatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'pagination': () =>
          Fluent2Pagination(page: 2, pages: 12, onChanged: (_) {}),
      'step progress': () =>
          const Fluent2StepProgress(count: 5, currentStep: 1, name: 'Storage'),
      'rating': () =>
          Fluent2Rating(value: 3, onChanged: (_) {}, semanticLabel: 'Storage'),
      'slider': () =>
          Fluent2Slider(value: .4, onChanged: (_) {}, semanticLabel: 'Storage'),
      'counter': () => const Fluent2Counter(value: 1284),
      'avatar group': () => const Fluent2AvatarGroup(
        people: [
          Fluent2AvatarPerson('Ana Diaz'),
          Fluent2AvatarPerson('Ben Lund'),
          Fluent2AvatarPerson('Cleo Maas'),
          Fluent2AvatarPerson('Dov Reed'),
          Fluent2AvatarPerson('Eli Young'),
          Fluent2AvatarPerson('Fay Brook'),
        ],
        max: 3,
      ),
      'bar chart': () => const Fluent2BarChart(
        bars: [
          Fluent2Bar('Mon', 1),
          Fluent2Bar('Tue', 3),
          Fluent2Bar('Wed', 2),
        ],
      ),
      'segment bar': () => const Fluent2SegmentBar(
        segments: [
          Fluent2SegmentBarPart('Photos', 40),
          Fluent2SegmentBarPart('Music', 25),
        ],
        total: 100,
      ),
    },
  );
}
