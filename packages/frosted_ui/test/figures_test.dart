// Frosted's own figures, in a language with digits of its own.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => FrostedApp(
      debugShowCheckedModeBanner: false,
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      home: FrostedScaffold(
        scroll: false,
        padding: EdgeInsets.zero,
        body: child,
      ),
    ),
    loadFonts: frostedLoadFonts,
    parts: {
      'one-time code': () => const FrostedInputOtp(labelText: 'Code'),
      'avatar group': () => const FrostedAvatarGroup([
        'Ana Diaz',
        'Ben Lund',
        'Cleo Maas',
        'Dov Reed',
        'Eli Young',
        'Fay Brook',
      ], max: 3),
      'line chart': () => const FrostedLineChart(
        label: 'Storage',
        series: [
          FrostedChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'area chart': () => const FrostedAreaChart(
        label: 'Storage',
        series: [
          FrostedChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'bar chart': () => const FrostedBarChart(
        label: 'Storage',
        series: [
          FrostedChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'pie chart': () => const FrostedPieChart(
        label: 'Storage',
        slices: [FrostedPieSlice('Photos', 40), FrostedPieSlice('Music', 25)],
      ),
      'sparkline': () => const FrostedSparkline([1, 3, 2], label: 'Storage'),
      'rating': () =>
          FrostedRating(value: 3, semanticLabel: 'Storage', onChanged: (_) {}),
      'number field': () =>
          FrostedNumberField(labelText: 'Photos', value: 12, onChanged: (_) {}),
      'gauge': () => const FrostedGauge(value: .4),
      'heatmap': () => const FrostedHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'badge': () => const FrostedBadge(12),
      'track': () => const FrostedTrack(
        bands: [
          FrostedBand(40, name: 'Photos'),
          FrostedBand(25, name: 'Music'),
        ],
        label: 'Storage',
        legend: true,
      ),
      'percent': () => const FrostedPercent(42),
      'counter': () => const FrostedCounter(1284),
      'counter number': () => const FrostedCounter.number(1284),
      'pagination': () =>
          FrostedPagination(pageCount: 12, selectedIndex: 2, onChanged: (_) {}),
      'step progress': () => const FrostedStepProgress(
        count: 5,
        currentStep: 1,
        name: Text('Storage'),
      ),
      'linear progress indicator': () =>
          const FrostedLinearProgressIndicator(label: 'Storage', value: .4),
      'circular progress indicator': () =>
          const FrostedCircularProgressIndicator(value: .4),
      'range slider': () => FrostedRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'slider': () =>
          FrostedSlider(value: .4, onChanged: (_) {}, semanticLabel: 'Storage'),
      'file upload': () => FrostedFileUpload(
        labelText: 'Files',
        onPressed: () {},
        files: const [
          FrostedUploadFile(Text('notes.txt'), bytes: 2400000),
          FrostedUploadFile(Text('song.mp'), bytes: 2400000, progress: .4),
        ],
      ),
    },
  );
}
