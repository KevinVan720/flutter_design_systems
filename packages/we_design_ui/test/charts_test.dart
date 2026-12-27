import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

import 'support.dart';

const List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
const _hours = WeChartValueFormat(suffix: ' h');

WeChartSeries _series(String label, List<double?> values) => WeChartSeries(
  label: label,
  points: [for (final (i, y) in values.indexed) WeChartPoint(i.toDouble(), y)],
);

final List<WeChartSeries> _one = [
  _series('Hours', [6, 7.5, 5, 8, 4]),
];
final List<WeChartSeries> _three = [
  _series('Design', [3, 4, null, 5, 3]),
  _series('Meetings', [2, 1, 3, 2, 1.5]),
  _series('Mail', [1, 1.5, 0, 0.5, -1]),
];

const List<WePieSlice> _spending = [
  WePieSlice(label: 'Rent', value: 1200),
  WePieSlice(label: 'Food', value: 430),
  WePieSlice(label: 'Travel', value: 210),
];

WeBarChart _bars({
  WeChartPointRef? highlighted,
  ValueChanged<WeChartPointRef?>? onActivePointChanged,
  VoidCallback? onShowTable,
  WeStyle? style,
}) => WeBarChart(
  semanticLabel: 'Hours this week',
  categories: _days,
  valueFormat: _hours,
  series: _one,
  highlighted: highlighted,
  onActivePointChanged: onActivePointChanged,
  onShowTable: onShowTable,
  style: style,
);

WeHeatmap _heatmap({ValueChanged<WeHeatmapCell?>? onActive}) => WeHeatmap(
  semanticLabel: 'Visits',
  rowLabels: const ['Mon', 'Tue'],
  columnLabels: const ['9', '12', '15'],
  values: const [
    [2, 8, 6],
    [4, null, 7],
  ],
  onActiveCellChanged: onActive,
);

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
        WeLineChart(semanticLabel: 'Hours', categories: _days, series: _one),
    'A line chart of numbers': () => const WeLineChart(
      semanticLabel: 'Speed',
      series: [
        WeChartSeries(
          label: 'Speed',
          points: [
            WeChartPoint(0, 1000),
            WeChartPoint(120, 1400),
            WeChartPoint(260, 1250),
          ],
        ),
      ],
    ),
    'A line chart of days': () => WeLineChart(
      semanticLabel: 'Weight',
      xAxis: WeChartXAxis.time,
      series: [
        WeChartSeries(
          label: 'Weight',
          points: [
            WeChartPoint.time(DateTime(2026, 3), 71),
            WeChartPoint.time(DateTime(2026, 4), 70.2),
            WeChartPoint.time(DateTime(2026, 6), 69.5),
          ],
        ),
      ],
    ),
    'A line chart with a gap': () => WeLineChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _three,
      highlighted: const WeChartPointRef(1, 2),
    ),
    'An area chart': () => WeAreaChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _three,
      highlighted: const WeChartPointRef(0, 4),
    ),
    'A bar chart': () => _bars(highlighted: const WeChartPointRef(0, 1)),
    'A bar chart of three': () =>
        WeBarChart(semanticLabel: 'Hours', categories: _days, series: _three),
    'A bar chart in rows': () => WeBarChart(
      semanticLabel: 'Hours by project',
      horizontal: true,
      categories: const ['Website', 'Prints for the hallway', 'Budget'],
      series: [
        _series('Hours', [14, 9, 6.5]),
      ],
      highlighted: const WeChartPointRef(0, 0),
    ),
    'A scatter chart': () => WeScatterChart(
      semanticLabel: 'Sleep',
      series: _three,
      highlighted: const WeChartPointRef(1, 2),
    ),
    'A chart without values': () => const WeLineChart(
      semanticLabel: 'Hours',
      series: [WeChartSeries(label: 'Hours', points: [])],
    ),
    'A donut chart': () => const WeDonutChart(
      semanticLabel: 'Spending',
      slices: _spending,
      center: Text('1,840'),
      highlighted: 1,
    ),
    'A donut of one slice': () => const WeDonutChart(
      semanticLabel: 'Spending',
      slices: [WePieSlice(label: 'Rent', value: 1)],
      highlighted: 0,
    ),
    'A donut with nothing in it': () =>
        const WeDonutChart(semanticLabel: 'Spending', slices: []),
    'A heatmap': _heatmap,
    'A gauge': () => const WeGauge(
      value: 0.7,
      semanticLabel: 'Storage',
      label: Text('of 512 GB'),
    ),
    'A small gauge': () => const WeGauge(
      value: 1240,
      max: 2000,
      size: 72,
      semanticLabel: 'Speed',
      valueFormat: WeChartValueFormat(suffix: ' rpm'),
    ),
    'A sparkline': () => const WeSparkline(values: [3, 4, 2, 6]),
    'A sparkline of one value': () => const WeSparkline(values: [3]),
    'A stat': () => const WeStat(
      label: 'Visits to the shop in the old town',
      value: '1,284,000',
      change: '12%',
      trend: WeStatTrend.up,
      comparison: 'than in the same week of last year',
      footnote: 'Without those of the team',
      history: [820, 940, 910, 1080],
    ),
  });

  group('At rest', () {
    testWidgets('a line has the accent', (tester) async {
      for (final theme in [WeThemeData.dark(), WeThemeData.light()]) {
        await show(
          tester,
          WeAreaChart(
            semanticLabel: 'Hours',
            categories: _days,
            series: _one,
            highlighted: const WeChartPointRef(0, 3),
          ),
          theme: theme,
        );
        final lit = await colour(tester);
        expect(lit.most, greaterThan(60));
      }
    });
  });

  group('A chart of columns', () {
    testWidgets('says the value under a pointer', (tester) async {
      final seen = <WeChartPointRef?>[];
      await show(tester, _bars(onActivePointChanged: seen.add));
      final box = tester.getRect(find.byType(WeBarChart));
      final mouse = await _mouse(tester, Offset(box.right - 20, box.center.dy));
      expect(seen.last, const WeChartPointRef(0, 4));
      expect(find.text('Fri'), findsOneWidget);
      expect(find.text('4 h'), findsOneWidget);
      expect(await lightestAt(tester), greaterThan(0.6));
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(seen.last, isNull);
      expect(find.text('4 h'), findsNothing);
    });

    testWidgets('keeps a tapped point until the next tap', (tester) async {
      await show(tester, _bars());
      final box = tester.getRect(find.byType(WeBarChart));
      await tester.tapAt(Offset(box.right - 20, box.center.dy));
      await tester.pumpAndSettle();
      expect(find.text('4 h'), findsOneWidget);
      await tester.tapAt(Offset(box.center.dx, box.bottom + 60));
      await tester.pumpAndSettle();
      expect(find.text('4 h'), findsNothing);
    });

    testWidgets('goes from point to point by the keys', (tester) async {
      final seen = <WeChartPointRef?>[];
      await show(tester, _bars(onActivePointChanged: seen.add));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(seen.last, const WeChartPointRef(0, 1));
      expect(find.text('7.5 h'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(seen.last, isNull);
    });

    testWidgets('runs from the right where the words do', (tester) async {
      final seen = <WeChartPointRef?>[];
      await show(
        tester,
        _bars(onActivePointChanged: seen.add),
        direction: TextDirection.rtl,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(seen.last, const WeChartPointRef(0, 1));
      final box = tester.getRect(find.byType(WeBarChart));
      await _mouse(tester, Offset(box.left + 20, box.center.dy));
      expect(seen.last, const WeChartPointRef(0, 4));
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
        WeBarChart(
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
      return tester.getSize(find.byType(WeBarChart)).height;
    }

    final short = await height('Prints');
    expect(await height('Prints for the hallway'), greaterThan(short + 40));
  });

  testWidgets('A chart without values says so', (tester) async {
    await show(
      tester,
      const WeBarChart(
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
      WeDonutChart(
        semanticLabel: 'Spending',
        slices: _spending,
        legend: false,
        center: const Text('All'),
        onActiveSliceChanged: seen.add,
      ),
    );
    expect(find.text('All'), findsOneWidget);
    final box = tester.getRect(find.byType(WeDonutChart));
    final rent = box.centerRight - const Offset(10, 0);
    final food = box.centerLeft + const Offset(10, 0);
    final (one, other) = (await pixel(tester, rent), await pixel(tester, food));
    await _mouse(tester, rent);
    expect(seen.last, 0);
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('1,200'), findsOneWidget);
    expect(find.text('All'), findsNothing);
    // The others are faint while one is picked.
    expect(await pixel(tester, rent), isSameColorAs(one));
    expect(await pixel(tester, food), isNot(isSameColorAs(other)));
  });

  testWidgets('A heatmap picks a cell by a tap and by the keys', (
    tester,
  ) async {
    final seen = <WeHeatmapCell?>[];
    await show(tester, _heatmap(onActive: seen.add));
    final box = tester.getRect(find.byType(WeHeatmap));
    await tester.tapAt(box.topRight + const Offset(-20, 14));
    await tester.pumpAndSettle();
    expect(seen.last, const WeHeatmapCell(0, 2));
    expect(find.text('6'), findsOneWidget);
    expect((await colour(tester)).most, greaterThan(40));
    await tester.tapAt(box.bottomCenter + const Offset(0, 60));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    final first = seen.last!;
    expect(first.row, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(seen.last, WeHeatmapCell(1, first.column));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(seen.last, isNull);
  });

  testWidgets('A picked cell keeps the grey of its value', (tester) async {
    for (final theme in [WeThemeData.dark(), WeThemeData.light()]) {
      Widget map(WeHeatmapCell? highlighted) => WeHeatmap(
        semanticLabel: 'Visits',
        rowLabels: const ['Mon', 'Tue'],
        columnLabels: const ['9', '12', '15'],
        values: const [
          [2, 8, 6],
          [4, null, 7],
        ],
        highlighted: highlighted,
      );
      await show(tester, map(null), theme: theme);
      final box = tester.getRect(find.byType(WeHeatmap));
      final cell = box.topRight + const Offset(-24, 14);
      final rest = await pixel(tester, cell);
      await show(tester, map(const WeHeatmapCell(0, 2)), theme: theme);
      final lit = await pixel(tester, cell);
      expect((lit.r - rest.r).abs(), lessThan(0.05));
      expect((lit.g - rest.g).abs(), lessThan(0.05));
      expect((lit.b - rest.b).abs(), lessThan(0.05));
      expect((await colour(tester)).most, greaterThan(40));
    }
  });

  group('A gauge', () {
    testWidgets('is red where the reading is wrong', (tester) async {
      await show(
        tester,
        const WeGauge(
          value: 0.95,
          low: 0.3,
          high: 0.8,
          optimum: 0.1,
          semanticLabel: 'Load',
        ),
      );
      final reading = tester.widget<Text>(find.text('95%'));
      expect(reading.style!.color, WeColors.dark.danger);
      expect((await colour(tester)).most, greaterThan(60));
      expect(find.bySemanticsLabel('Load'), findsOne);
    });
  });

  testWidgets('A sparkline is a picture with a name, or nothing', (
    tester,
  ) async {
    await show(
      tester,
      const Column(
        children: [
          WeSparkline(values: [1, 3, 2], semanticLabel: 'Rising'),
          WeSparkline(values: [1, 3, 2]),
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
      (true, WeColors.dark.accent),
      (false, WeColors.dark.danger),
    ]) {
      await show(
        tester,
        WeStat(
          label: 'Waiting',
          value: '3.4 min',
          change: '0.6 min',
          trend: WeStatTrend.up,
          increaseIsPositive: good,
        ),
      );
      final moved = tester.widget<Text>(find.textContaining('+0.6 min'));
      expect(moved.style!.color, ink);
    }
    expect(find.bySemanticsLabel(RegExp('Waiting')), findsOne);
  });
}
