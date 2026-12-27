// Hyper's own figures, in a language with digits of its own.
import 'package:hyper_ui/hyper_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

import 'every_part.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => HyperApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: hyperLoadFonts,
    parts: {
      'one-time code': () => const HyperOtpField(labelText: 'Code'),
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
        'line chart',
        'area chart',
        'scatter chart',
        'donut chart',
        'avatar group',
        'sound',
      ])
        part: everyPart[part]!,
      'gauge': () => const HyperGauge(value: .4, semanticLabel: 'Storage'),
      'meter': () => const HyperMeter(value: .4, semanticLabel: 'Storage'),
      'heatmap': () => const HyperHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'counter': () => const HyperCounter(value: 1284),
    },
  );
}
