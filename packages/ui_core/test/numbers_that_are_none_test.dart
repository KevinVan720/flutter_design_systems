// What an app has no number for (an average of nothing, 0 / 0), and numbers
// that are all the same or stand at one place.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  const none = 0.0 / 0.0;
  Widget box(Widget child) =>
      harness(Center(child: SizedBox(width: 300, height: 200, child: child)));
  String value(WidgetTester tester, Type part) =>
      tester.getSemantics(find.byType(part)).getSemanticsData().value;

  testWidgets('RawChart: it is a gap', (tester) async {
    final handle = tester.ensureSemantics();
    for (final y in [none, double.infinity, double.negativeInfinity, null]) {
      late RawChartDetails chart;
      final series = [
        RawChartSeries(
          label: 'Ann',
          points: [
            const RawChartPoint(0, 1),
            RawChartPoint(1, y),
            const RawChartPoint(none, 7),
            const RawChartPoint(2, 5),
          ],
        ),
      ];
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        box(
          RawChart(
            semanticLabel: 'Hours',
            series: series,
            builder: (_, details) {
              chart = details;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(chart.series.single.points.map((p) => p.y), [1, null, null, 5]);
      expect(value(tester, RawChart), isNot(contains('NaN')));
      await tester.pumpWidget(
        box(
          RawChartTable(
            series: series,
            xHeader: 'Day',
            cellBuilder: (_, cell) => Text(cell.text),
          ),
        ),
      );
      expect(find.text('NaN'), findsNothing);
    }
    handle.dispose();
  });

  testWidgets('RawPieChart: it is no slice', (tester) async {
    late RawPieChartDetails pie;
    await tester.pumpWidget(
      box(
        RawPieChart(
          semanticLabel: 'Costs',
          slices: const [
            RawPieSlice(label: 'Rent', value: 3),
            RawPieSlice(label: 'None', value: none),
            RawPieSlice(label: 'Food', value: 1),
          ],
          builder: (_, details) {
            pie = details;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(pie.slices.map((slice) => slice.share), [0.75, 0, 0.25]);
  });

  testWidgets('RawProgress, RawMeter and RawGauge: it is nothing yet, not '
      'all of it', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      box(
        RawProgress(
          value: none,
          builder: (_, details) {
            expect(details.fraction, 0);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(value(tester, RawProgress), '0');
    await tester.pumpWidget(
      box(
        RawMeter(
          value: none,
          min: 20,
          max: 40,
          builder: (_, details) {
            expect((details.value, details.fraction), (20, 0));
            return const SizedBox();
          },
        ),
      ),
    );
    expect(value(tester, RawMeter), '0%');
    await tester.pumpWidget(
      box(
        RawGauge(
          value: none,
          min: 0,
          max: 10,
          builder: (_, details) {
            expect(details.value, 0);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('RawHeatmap: it is an empty cell, and equal numbers stand in '
      'the middle of the scale', (tester) async {
    late RawHeatmapDetails map;
    Future<void> show(List<List<double?>> values) => tester.pumpWidget(
      box(
        RawHeatmap(
          semanticLabel: 'Visits',
          values: values,
          rowLabels: const ['Mon'],
          columnLabels: const ['1', '2', '3'],
          builder: (_, details) {
            map = details;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    await show([
      [1, none, 5],
    ]);
    expect(tester.takeException(), isNull);
    expect(map.values, [
      [1, null, 5],
    ]);
    expect((map.min, map.max), (1, 5));
    expect([map.fractionOf(1), map.fractionOf(5)], [0, 1]);
    for (final all in [0.0, 5.0]) {
      await show([
        [all, all, all],
      ]);
      expect(map.fractionOf(all), 0.5);
    }
  });

  testWidgets('RawChartTable: each point has its row, also several at one x', (
    tester,
  ) async {
    final rows = <int, List<String>>{};
    await tester.pumpWidget(
      box(
        RawChartTable(
          xHeader: 'Size',
          series: const [
            RawChartSeries(
              label: 'Ann',
              points: [
                RawChartPoint(1, 10),
                RawChartPoint(2, 20),
                RawChartPoint(2, 21),
                RawChartPoint(2, 22),
              ],
            ),
            RawChartSeries(
              label: 'Ben',
              points: [RawChartPoint(2, 30), RawChartPoint(3, 31)],
            ),
          ],
          cellBuilder: (_, cell) {
            (rows[cell.row] ??= []).add(cell.text);
            return Text(cell.text);
          },
        ),
      ),
    );
    expect(rows.values, [
      ['Size', 'Ann', 'Ben'],
      ['1', '10', ''],
      ['2', '20', '30'],
      ['2', '21', ''],
      ['2', '22', ''],
      ['3', '', '31'],
    ]);
  });
}
