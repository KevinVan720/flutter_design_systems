// One's own figures, in a language with digits of its own.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

import 'every_part.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => OneApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    loadFonts: oneLoadFonts,
    parts: {
      'one-time code': () => const OneOtpField(labelText: 'Code'),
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
      'gauge': () => const OneGauge(value: .4, semanticLabel: 'Storage'),
      'meter': () => const OneMeter(value: .4, semanticLabel: 'Storage'),
      'heatmap': () => const OneHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'counter': () => const OneCounter(value: 1284),
    },
  );
}
