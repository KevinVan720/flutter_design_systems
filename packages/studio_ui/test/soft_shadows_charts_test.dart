// The glow of a chart's marks is not one the web's engine blurs in passes of its own.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _check = DesignBlurCheck(label: 'Studio', mostOnWeb: 0);

Map<String, Widget> _parts() => {
  'bars': const StudioBarChart(
    semanticLabel: 'Hours',
    labels: ['Mon', 'Tue', 'Wed'],
    series: [
      StudioSeries('Hours', [12, 30, 22]),
    ],
  ),
  'a heatmap': const StudioHeatmap(
    semanticLabel: 'Commits',
    values: [
      [1, 4, 0],
      [3, 2, 4],
    ],
    rowLabels: ['Mon', 'Tue'],
    columnLabels: ['Early', 'Noon', 'Late'],
  ),
  'a gauge': const StudioGauge(value: .6, semanticLabel: 'Storage'),
  'points': const StudioScatterChart(
    semanticLabel: 'Height and weight',
    series: [
      RawChartSeries(
        label: 'One',
        points: [RawChartPoint(0, 1), RawChartPoint(1, 3), RawChartPoint(2, 2)],
      ),
      RawChartSeries(
        label: 'Two',
        points: [RawChartPoint(0, 2), RawChartPoint(1, 1), RawChartPoint(2, 3)],
      ),
      RawChartSeries(
        label: 'Three',
        points: [RawChartPoint(0, 3), RawChartPoint(1, 2), RawChartPoint(2, 1)],
      ),
    ],
  ),
};

Widget _page(Widget part, Brightness brightness) => StudioApp(
  theme: StudioThemeData.light(),
  darkTheme: StudioThemeData.dark(),
  brightness: brightness,
  home: Center(child: SizedBox(width: 320, child: part)),
);

void main() {
  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: part) in _parts().entries) {
      testWidgets('$name, ${brightness.name}', (tester) async {
        tester.view
          ..physicalSize = const Size(1206, 1500)
          ..devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_page(part, brightness));
        await tester.pumpAndSettle();
        expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
      });
    }
  }
}
