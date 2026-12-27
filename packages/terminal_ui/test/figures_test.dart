// Terminal's own figures, in a language with digits of its own.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => TermApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: termLoadFonts,
    parts: {
      'one-time code': () => const TermOtpField(semanticLabel: 'Code'),
      'sparkline': () =>
          const TermSparkline(values: [1, 3, 2], semanticLabel: 'Storage'),
      'bar chart': () =>
          const TermBarChart(bars: [('Photos', 40), ('Music', 25)]),
      'line chart': () => const TermLineChart(
        series: [
          TermSeries(label: 'Photos', values: [1, 3, 2]),
        ],
      ),
      'area chart': () => const TermAreaChart(
        series: [
          TermSeries(label: 'Photos', values: [1, 3, 2]),
        ],
      ),
      'gauge': () => const TermGauge(value: .4),
      'heatmap': () => const TermHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'scatter chart': () => const TermScatterChart(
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
      'badge': () => const TermBadge(count: 12),
      'avatar group': () => const TermAvatarGroup(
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
      'counter': () => const TermCounter(value: 1284),
      'progress bar': () => const TermProgressBar(
        value: .4,
        showPercent: true,
        semanticLabel: 'Storage',
      ),
      'number field': () => TermNumberField(
        value: 12,
        onChanged: (_) {},
        semanticLabel: 'Storage',
      ),
      'slider': () =>
          TermSlider(value: .4, onChanged: (_) {}, semanticLabel: 'Storage'),
      'range slider': () => TermRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'meter': () => const TermMeter(value: .4, label: Text('Storage')),
      'meter of parts': () => const TermMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        label: Text('Storage'),
        total: 100,
      ),
      'rating': () => TermRating(
        value: 3,
        onChanged: (_) {},
        semanticLabel: 'Storage',
        showCount: true,
      ),
      'pagination': () =>
          TermPagination(page: 2, pageCount: 12, onChanged: (_) {}),
    },
  );
}
