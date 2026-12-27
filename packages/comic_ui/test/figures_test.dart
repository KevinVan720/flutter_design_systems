// Comic's own figures, in a language with digits of its own.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => ComicApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: comicLoadFonts,
    parts: {
      'one-time code': () => const ComicInputOtp(labelText: 'Code'),
      'number field': () => ComicNumberField(value: 12, onChanged: (_) {}),
      'rating': () => ComicRating(value: 3, onChanged: (_) {}),
      'pie chart': () => const ComicPieChart(
        slices: [ComicSlice('Photos', 40), ComicSlice('Music', 25)],
      ),
      'step progress': () => const ComicStepProgress(
        count: 5,
        currentStep: 1,
        name: Text('Storage'),
      ),
      'pagination': () =>
          ComicPagination(pageCount: 12, page: 2, onPageChanged: (_) {}),
      'circular progress indicator': () => const ComicCircularProgressIndicator(
        value: .4,
        semanticLabel: 'Storage',
      ),
      'linear progress indicator': () => const ComicLinearProgressIndicator(
        value: .4,
        semanticLabel: 'Storage',
      ),
      'badge': () => const ComicBadge(12),
      'meter': () => const ComicMeter(label: Text('Storage'), value: .4),
      'slider': () =>
          ComicSlider(label: 'Storage', value: .4, onChanged: (_) {}),
      'chart': () => const ComicChart(
        semanticLabel: 'Storage',
        series: [
          ComicChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'line chart': () => const ComicLineChart(
        semanticLabel: 'Storage',
        series: [
          ComicChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'area chart': () => const ComicAreaChart(
        semanticLabel: 'Storage',
        series: [
          ComicChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'bar chart': () => const ComicBarChart(
        semanticLabel: 'Storage',
        series: [
          ComicChartSeries('Photos', [1, 3, 2]),
        ],
        labels: ['Mon', 'Tue', 'Wed'],
      ),
      'sparkline': () =>
          const ComicSparkline(semanticLabel: 'Storage', values: [1, 3, 2]),
      'gauge': () => const ComicGauge(value: .4),
      'heatmap': () => const ComicHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'range slider': () => ComicRangeSlider(
        label: 'Storage',
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'counter': () => const ComicCounter(value: 1284),
      'avatar group': () => const ComicAvatarGroup([
        ComicAvatarGroupMember('AD'),
        ComicAvatarGroupMember('BL'),
        ComicAvatarGroupMember('CM'),
        ComicAvatarGroupMember('DR'),
        ComicAvatarGroupMember('EY'),
        ComicAvatarGroupMember('FB'),
      ], max: 3),
      'bar': () => const ComicBar(value: 5, of: 6, label: 'Photos'),
      'bar list': () => const ComicBarList(
        entries: [ComicBarEntry('Photos', 40), ComicBarEntry('Music', 25)],
      ),
      'units': () => const ComicUnits([
        ComicUnitColumn('Mon', 2),
        ComicUnitColumn('Tue', 3, now: true),
      ]),
      'file upload': () => ComicFileUpload(
        labelText: 'Files',
        onChoose: () {},
        files: const [ComicDroppedFile('notes.txt', progress: .4)],
      ),
    },
  );
}
