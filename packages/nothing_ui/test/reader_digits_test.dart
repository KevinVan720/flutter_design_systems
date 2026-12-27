// Nothing's own figures, in a language with digits of its own.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/figures.dart';

import 'every_part.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => NothingApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: nothingLoadFonts,
    parts: {
      'one-time code': () => const NothingOtpField(labelText: 'Code'),
      for (final part in const [
        'pagination',
        'page dots',
        'steps',
        'number field',
        'rating',
        'slider',
        'range slider',
        'calendar',
        'range calendar',
        'typed day',
        'time field',
        'ruler',
        'dial',
        'column chart',
        'sound',
      ])
        part: everyPart[part]!,
      'line chart': () => const NothingLineChart(
        semanticLabel: 'Storage',
        series: [
          NothingChartSeries(
            label: 'Photos',
            points: [
              NothingChartPoint(0, 1),
              NothingChartPoint(1, 3),
              NothingChartPoint(2, 2),
            ],
          ),
        ],
      ),
      'area chart': () => const NothingAreaChart(
        semanticLabel: 'Storage',
        series: [
          NothingChartSeries(
            label: 'Photos',
            points: [
              NothingChartPoint(0, 1),
              NothingChartPoint(1, 3),
              NothingChartPoint(2, 2),
            ],
          ),
        ],
      ),
      'gauge': () => const NothingGauge(value: .4, semanticLabel: 'Storage'),
      'meter': () => const NothingMeter(value: .4, semanticLabel: 'Storage'),
      'heatmap': () => const NothingHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'donut chart': () => const NothingDonutChart(
        semanticLabel: 'Storage',
        slices: [
          NothingPieSlice(label: 'Photos', value: 40),
          NothingPieSlice(label: 'Music', value: 25),
        ],
      ),
      'avatar group': () => const NothingAvatarGroup(
        max: 2,
        children: [
          NothingAvatar(initials: 'AD'),
          NothingAvatar(initials: 'BL'),
          NothingAvatar(initials: 'CM'),
          NothingAvatar(initials: 'DR'),
        ],
      ),
      'counter': () => const NothingCounter(value: 1284),
    },
  );
}
