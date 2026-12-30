// A series has the same colour in every chart: the third of a scatter chart was violet, that of a bar chart the lead
// block's colour.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// The colours of the legend's squares, in order.
List<int> _legend(WidgetTester tester, List<String> names) => [
  for (final name in names)
    () {
      final canvas = TestRecordingCanvas();
      tester
          .renderObject(
            find
                .ancestor(of: find.text(name), matching: find.byType(Row))
                .first,
          )
          .paint(TestRecordingPaintingContext(canvas), Offset.zero);
      return canvas.invocations
          .expand((call) => call.invocation.positionalArguments)
          .whereType<Paint>()
          .first
          .color
          .toARGB32();
    }(),
];

void main() {
  testWidgets('series have the same colours in a bar and a scatter chart', (
    tester,
  ) async {
    const names = ['Cats', 'Dogs', 'Birds', 'Fish', 'Frogs'];
    Future<List<int>> colours(Widget chart) async {
      await tester.pumpWidget(BrutalApp(home: Center(child: chart)));
      await tester.pumpAndSettle();
      return _legend(tester, names);
    }

    final bars = await colours(
      BrutalBarChart(
        semanticLabel: 'Pets',
        labels: const ['2025', '2026'],
        series: [
          for (final name in names) BrutalSeries(name, const [3, 4]),
        ],
      ),
    );
    final points = await colours(
      BrutalScatter(
        semanticLabel: 'Pets',
        series: [
          for (final (i, name) in names.indexed)
            RawChartSeries(
              label: name,
              points: [RawChartPoint(i.toDouble(), 2), RawChartPoint(i + 1, 3)],
            ),
        ],
      ),
    );
    expect(points, bars);
    expect(bars.toSet(), hasLength(5));
  });
}
