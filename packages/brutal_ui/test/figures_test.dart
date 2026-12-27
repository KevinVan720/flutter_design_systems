// Brutal's own figures, in a language with digits of its own.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => BrutalApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: brutalLoadFonts,
    parts: {
      'one-time code': () => const BrutalCodeField(labelText: 'Code'),
      'line chart': () => const BrutalLineChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          BrutalSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'area chart': () => const BrutalAreaChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          BrutalSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'bar chart': () => const BrutalBarChart(
        labels: ['Mon', 'Tue', 'Wed'],
        series: [
          BrutalSeries('Photos', [1, 3, 2]),
        ],
        semanticLabel: 'Storage',
      ),
      'pie chart': () => const BrutalPieChart(
        slices: [BrutalSlice('Photos', 40), BrutalSlice('Music', 25)],
        semanticLabel: 'Storage',
      ),
      'sparkline': () =>
          const BrutalSparkline(values: [1, 3, 2], semanticLabel: 'Storage'),
      'stepper': () => BrutalStepper(value: 12, onChanged: (_) {}),
      'counter': () => const BrutalCounter(value: 1284),
      'avatar group': () => const BrutalAvatarGroup(
        avatars: [
          BrutalAvatar(name: 'Ana Diaz'),
          BrutalAvatar(name: 'Ben Lund'),
          BrutalAvatar(name: 'Cleo Maas'),
          BrutalAvatar(name: 'Dov Reed'),
          BrutalAvatar(name: 'Eli Young'),
          BrutalAvatar(name: 'Fay Brook'),
        ],
        max: 3,
      ),
      'badge': () => const BrutalBadge(count: 12),
      'meter': () => const BrutalMeter(value: .4, label: Text('Storage')),
      'meter of parts': () => const BrutalMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
      ),
      'progress bar': () =>
          const BrutalProgressBar(value: .4, semanticLabel: 'Storage'),
      'gauge': () => const BrutalGauge(value: .4),
      'heatmap': () => const BrutalHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'slider': () =>
          BrutalSlider(value: .4, onChanged: (_) {}, semanticLabel: 'Storage'),
      'range slider': () => BrutalRangeSlider(
        values: const BrutalRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'rating': () => BrutalRating(value: 3, onChanged: (_) {}),
      'pagination': () =>
          BrutalPagination(page: 2, pageCount: 12, onPageChanged: (_) {}),
      'step progress': () => const BrutalStepProgress(
        steps: ['Plan', 'Build', 'Ship'],
        currentStep: 1,
      ),
    },
  );
}
