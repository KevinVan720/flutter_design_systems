import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:hyper_design_ui/src/parts/chart_parts.dart' show HyperPlotFocus;

import 'support.dart';

const List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
const _hours = HyperChartValueFormat(suffix: ' h');

HyperChartSeries _series(String label, List<double?> values) =>
    HyperChartSeries(
      label: label,
      points: [
        for (final (i, y) in values.indexed) HyperChartPoint(i.toDouble(), y),
      ],
    );

final List<HyperChartSeries> _one = [
  _series('Hours', [6, 7.5, 5, 8, 4]),
];
final List<HyperChartSeries> _three = [
  _series('Design', [3, 4, null, 5, 3]),
  _series('Meetings', [2, 1, 3, 2, 1.5]),
  _series('Mail', [1, 1.5, 0, 0.5, -1]),
];

const List<HyperPieSlice> _spending = [
  HyperPieSlice(label: 'Rent', value: 1200),
  HyperPieSlice(label: 'Food', value: 430),
  HyperPieSlice(label: 'Travel', value: 210),
];

HyperBarChart _bars({
  HyperChartPointRef? highlighted,
  ValueChanged<HyperChartPointRef?>? onActivePointChanged,
  VoidCallback? onShowTable,
  HyperStyle? style,
}) => HyperBarChart(
  semanticLabel: 'Hours this week',
  categories: _days,
  valueFormat: _hours,
  series: _one,
  highlighted: highlighted,
  onActivePointChanged: onActivePointChanged,
  onShowTable: onShowTable,
  style: style,
);

HyperHeatmap _heatmap({ValueChanged<HyperHeatmapCell?>? onActive}) =>
    HyperHeatmap(
      semanticLabel: 'Visits',
      rowLabels: const ['Mon', 'Tue'],
      columnLabels: const ['9', '12', '15'],
      values: const [
        [2, 8, 6],
        [4, null, 7],
      ],
      onActiveCellChanged: onActive,
    );

/// Where the marks stand, inside the figures and names round them.
Rect _plot(WidgetTester tester) =>
    tester.getRect(find.byType(HyperPlotFocus)).deflate(5);

Future<TestGesture> _mouse(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(at);
  await tester.pumpAndSettle();
  return mouse;
}

void main() {
  buildsEverywhere({
    'A line chart': () =>
        HyperLineChart(semanticLabel: 'Hours', categories: _days, series: _one),
    'A line chart of numbers': () => const HyperLineChart(
      semanticLabel: 'Speed',
      series: [
        HyperChartSeries(
          label: 'Speed',
          points: [
            HyperChartPoint(0, 1000),
            HyperChartPoint(120, 1400),
            HyperChartPoint(260, 1250),
          ],
        ),
      ],
    ),
    'A line chart of days': () => HyperLineChart(
      semanticLabel: 'Weight',
      xAxis: HyperChartXAxis.time,
      series: [
        HyperChartSeries(
          label: 'Weight',
          points: [
            HyperChartPoint.time(DateTime(2026, 3), 71),
            HyperChartPoint.time(DateTime(2026, 4), 70.2),
            HyperChartPoint.time(DateTime(2026, 6), 69.5),
          ],
        ),
      ],
    ),
    'A line chart with a gap': () => HyperLineChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _three,
      highlighted: const HyperChartPointRef(1, 2),
    ),
    'An area chart': () => HyperAreaChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _three,
      highlighted: const HyperChartPointRef(0, 4),
    ),
    'A bar chart': () => _bars(highlighted: const HyperChartPointRef(0, 1)),
    'A bar chart of three': () => HyperBarChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _three,
    ),
    'A bar chart in rows': () => HyperBarChart(
      semanticLabel: 'Hours by project',
      horizontal: true,
      categories: const ['Website', 'Prints for the hallway', 'Budget'],
      series: [
        _series('Hours', [14, 9, 6.5]),
      ],
      highlighted: const HyperChartPointRef(0, 0),
    ),
    'A scatter chart': () => HyperScatterChart(
      semanticLabel: 'Sleep',
      series: _three,
      highlighted: const HyperChartPointRef(1, 2),
    ),
    'A chart without values': () => const HyperLineChart(
      semanticLabel: 'Hours',
      series: [HyperChartSeries(label: 'Hours', points: [])],
    ),
    'A donut chart': () => const HyperDonutChart(
      semanticLabel: 'Spending',
      slices: _spending,
      center: Text('1,840'),
      highlighted: 1,
    ),
    'A donut of one slice': () => const HyperDonutChart(
      semanticLabel: 'Spending',
      slices: [HyperPieSlice(label: 'Rent', value: 1)],
      highlighted: 0,
    ),
    'A donut with nothing in it': () =>
        const HyperDonutChart(semanticLabel: 'Spending', slices: []),
    'A heatmap': _heatmap,
    'A gauge': () => const HyperGauge(
      value: 0.7,
      semanticLabel: 'Storage',
      label: Text('of 512 GB'),
    ),
    'A small gauge': () => const HyperGauge(
      value: 1240,
      max: 2000,
      size: 72,
      semanticLabel: 'Speed',
      valueFormat: HyperChartValueFormat(suffix: ' rpm'),
    ),
    'A sparkline': () => const HyperSparkline(values: [3, 4, 2, 6]),
    'A sparkline of one value': () => const HyperSparkline(values: [3]),
    'A stat': () => const HyperStat(
      label: 'Visits to the shop in the old town',
      value: '1,284,000',
      change: '12%',
      trend: HyperStatTrend.up,
      comparison: 'than in the same week of last year',
      footnote: 'Without those of the team',
      history: [820, 940, 910, 1080],
    ),
  });

  group('A chart of columns', () {
    testWidgets('says the value under a pointer', (tester) async {
      final seen = <HyperChartPointRef?>[];
      await show(tester, _bars(onActivePointChanged: seen.add));
      final plot = _plot(tester);
      final mouse = await _mouse(
        tester,
        Offset(plot.right - 20, plot.center.dy),
      );
      expect(seen.last, const HyperChartPointRef(0, 4));
      expect(find.text('Fri'), findsOneWidget);
      expect(find.text('4 h'), findsOneWidget);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(seen.last, isNull);
      expect(find.text('4 h'), findsNothing);
    });

    testWidgets('keeps a tapped point until the next tap', (tester) async {
      await show(tester, _bars());
      final box = tester.getRect(find.byType(HyperBarChart));
      final plot = _plot(tester);
      await tester.tapAt(Offset(plot.right - 20, plot.center.dy));
      await tester.pumpAndSettle();
      expect(find.text('4 h'), findsOneWidget);
      await tester.tapAt(Offset(box.center.dx, box.bottom + 60));
      await tester.pumpAndSettle();
      expect(find.text('4 h'), findsNothing);
    });

    testWidgets('goes from point to point by the keys', (tester) async {
      final seen = <HyperChartPointRef?>[];
      await show(tester, _bars(onActivePointChanged: seen.add));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(seen.last, const HyperChartPointRef(0, 1));
      expect(find.text('7.5 h'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(seen.last, isNull);
    });

    testWidgets('runs from the right where the words do', (tester) async {
      final seen = <HyperChartPointRef?>[];
      await show(
        tester,
        _bars(onActivePointChanged: seen.add),
        direction: TextDirection.rtl,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(seen.last, const HyperChartPointRef(0, 1));
      final plot = _plot(tester);
      await _mouse(tester, Offset(plot.left + 20, plot.center.dy));
      expect(seen.last, const HyperChartPointRef(0, 4));
    });

    testWidgets('has a name, a summary and a table for a screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var shown = 0;
      await show(tester, _bars(onShowTable: () => shown++));
      final chart = find.semantics.byLabel(RegExp('Hours this week'));
      expect(chart, findsOne);
      final node = chart.evaluate().first;
      expect('${node.label} ${node.value}', contains('5 points'));
      final table = CustomSemanticsAction.getIdentifier(
        const CustomSemanticsAction(label: 'Show data table'),
      );
      expect(node.getSemanticsData().customSemanticsActionIds, contains(table));
      node.owner!.performAction(node.id, SemanticsAction.customAction, table);
      expect(shown, 1);
      semantics.dispose();
    });
  });

  testWidgets('A row is as high as its name needs', (tester) async {
    Future<double> height(String name) async {
      await show(
        tester,
        HyperBarChart(
          semanticLabel: 'Hours by project',
          horizontal: true,
          categories: [name, 'Budget'],
          series: [
            _series('Hours', [9, 6.5]),
          ],
        ),
        width: 280,
        scale: 2,
      );
      return tester.getSize(find.byType(HyperBarChart)).height;
    }

    final short = await height('Prints');
    expect(await height('Prints for the hallway'), greaterThan(short + 40));
  });

  testWidgets('A chart without values says so', (tester) async {
    await show(
      tester,
      const HyperBarChart(
        semanticLabel: 'Hours',
        categories: [],
        series: [],
        emptyLabel: 'No hours yet',
      ),
    );
    expect(find.text('No hours yet'), findsOneWidget);
  });

  testWidgets('A donut names the slice under a pointer in its middle', (
    tester,
  ) async {
    final seen = <int?>[];
    await show(
      tester,
      HyperDonutChart(
        semanticLabel: 'Spending',
        slices: _spending,
        legend: false,
        center: const Text('All'),
        onActiveSliceChanged: seen.add,
      ),
    );
    expect(find.text('All'), findsOneWidget);
    final box = tester.getRect(find.byType(HyperDonutChart));
    await _mouse(tester, box.centerRight - const Offset(10, 0));
    expect(seen.last, 0);
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('1,200'), findsOneWidget);
    expect(find.text('All'), findsNothing);
  });

  testWidgets('A heatmap picks a cell by a tap and by the keys', (
    tester,
  ) async {
    final seen = <HyperHeatmapCell?>[];
    await show(tester, _heatmap(onActive: seen.add));
    final box = tester.getRect(find.byType(HyperHeatmap));
    await tester.tapAt(box.topRight + const Offset(-20, 14));
    await tester.pumpAndSettle();
    expect(seen.last, const HyperHeatmapCell(0, 2));
    expect(find.text('6'), findsOneWidget);
    await tester.tapAt(box.bottomCenter + const Offset(0, 60));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    final first = seen.last!;
    expect(first.row, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(seen.last, HyperHeatmapCell(1, first.column));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(seen.last, isNull);
  });

  group('A gauge', () {
    testWidgets('says its reading', (tester) async {
      await show(
        tester,
        const HyperGauge(value: 0.7, semanticLabel: 'Storage'),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Storage')),
        isSemantics(value: '70%'),
      );
    });
  });

  testWidgets('A sparkline is a picture with a name, or nothing', (
    tester,
  ) async {
    await show(
      tester,
      const Column(
        children: [
          HyperSparkline(values: [1, 3, 2], semanticLabel: 'Rising'),
          HyperSparkline(values: [1, 3, 2]),
        ],
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Rising')),
      isSemantics(isImage: true),
    );
  });

  testWidgets('A stat says whether a change is good', (tester) async {
    for (final (good, ink) in [
      (true, HyperColors.light.success),
      (false, HyperColors.light.danger),
    ]) {
      await show(
        tester,
        HyperStat(
          label: 'Waiting',
          value: '3.4 min',
          change: '0.6 min',
          trend: HyperStatTrend.up,
          increaseIsPositive: good,
        ),
      );
      final moved = tester.widget<Text>(find.textContaining('+0.6 min'));
      expect(moved.style!.color, ink);
    }
    expect(find.bySemanticsLabel(RegExp('Waiting')), findsOne);
  });

  testWidgets('The figures stand at the end of the plot', (tester) async {
    for (final direction in TextDirection.values) {
      await show(tester, _bars(), width: 360, direction: direction);
      final all = tester.getRect(find.byType(HyperBarChart));
      final plot = _plot(tester);
      final (start, end) = direction == TextDirection.ltr
          ? (plot.left - all.left, all.right - plot.right)
          : (all.right - plot.right, plot.left - all.left);
      expect(start, 0, reason: '$direction');
      expect(end, greaterThan(20), reason: '$direction');
    }
  });
}
