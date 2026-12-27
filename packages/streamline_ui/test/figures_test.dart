// Streamline's own figures, in a language with digits of its own.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => StreamlineApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: streamlineLoadFonts,
    parts: {
      'one-time code': () => const StreamlineOtpField(semanticLabel: 'Code'),
      'line chart': () => const StreamlineLineChart(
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
      'area chart': () => const StreamlineAreaChart(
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
      'bar chart': () => const StreamlineBarChart(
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
      'scatter chart': () => const StreamlineScatterChart(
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
      'avatar group': () => const StreamlineAvatarGroup(
        max: 3,
        children: [
          StreamlineAvatar(initials: 'AD'),
          StreamlineAvatar(initials: 'BL'),
          StreamlineAvatar(initials: 'CM'),
          StreamlineAvatar(initials: 'DR'),
          StreamlineAvatar(initials: 'EY'),
          StreamlineAvatar(initials: 'FB'),
        ],
      ),
      'rating': () => StreamlineRating(value: 3, onChanged: (_) {}),
      'donut chart': () => const StreamlineDonutChart(
        slices: [
          RawPieSlice(label: 'Photos', value: 40),
          RawPieSlice(label: 'Music', value: 25),
        ],
        semanticLabel: 'Storage',
      ),
      'number field': () => StreamlineNumberField(value: 12, onChanged: (_) {}),
      'range slider': () => StreamlineRangeSlider(
        values: const RawRangeValues(.2, .6),
        onChanged: (_) {},
      ),
      'gauge': () => const StreamlineGauge(value: .4),
      'heatmap': () => const StreamlineHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'pagination': () =>
          StreamlinePagination(page: 2, count: 12, onChanged: (_) {}),
      'step progress': () => const StreamlineStepProgress(
        steps: ['Plan', 'Build', 'Ship'],
        current: 1,
      ),
      'slider': () => StreamlineSlider(
        value: .4,
        onChanged: (_) {},
        semanticLabel: 'Storage',
      ),
      'meter': () => const StreamlineMeter(value: .4, semanticLabel: 'Storage'),
      'meter of parts': () => const StreamlineMeter.parts(
        [RawMeterPart('Photos', 40), RawMeterPart('Music', 25)],
        total: 100,
        semanticLabel: 'Storage',
      ),
      'counter': () => const StreamlineCounter(value: 1284),
    },
  );
}
