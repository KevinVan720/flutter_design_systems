// Ant Design's own figures, in a language with digits of its own.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/figures.dart';

import 'every_part.dart';

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => AntApp(
      theme: brightness == Brightness.dark
          ? AntThemeData.dark()
          : AntThemeData.light(),
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    parts: {
      for (final part in const [
        'pagination',
        'page indicator',
        'horizontal steps',
        'number with sides',
        'calendar',
        'time picker',
        'rate',
        'ruler picker',
        'dial picker',
        'range slider',
        'counter',
        'sound bars',
        'scatter chart',
        '1 line chart',
        '1 area chart',
        '1 column chart',
        '1 row chart',
      ])
        part: everyPart[part]!,
      'slider': () => const AntSlider(value: 40, onChanged: any),
      'pie chart': () => const AntPieChart(
        semanticLabel: 'Storage',
        slices: [
          AntPieSlice(label: 'Photos', value: 40),
          AntPieSlice(label: 'Music', value: 25),
        ],
      ),
      'badge': () => const AntBadge(count: 120, child: Text('Tasks')),
      'gauge': () => const AntGauge(value: 0.4, semanticLabel: 'Storage'),
      'heatmap': () => const AntHeatmap(
        values: [
          [1, 2],
          [3, 4],
        ],
        rowLabels: ['Mon', 'Tue'],
        columnLabels: ['Early', 'Late'],
        semanticLabel: 'Storage',
      ),
      'progress': () => const AntProgress(value: 0.4),
    },
  );
}
