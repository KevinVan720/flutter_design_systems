import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:backlit_ui/backlit_ui.dart';

import 'support.dart';

const List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
const _hours = BacklitChartValueFormat(suffix: ' h');

BacklitChartSeries _series(String label, List<double?> values) =>
    BacklitChartSeries(
      label: label,
      points: [
        for (final (i, y) in values.indexed) BacklitChartPoint(i.toDouble(), y),
      ],
    );

final List<BacklitChartSeries> _one = [
  _series('Hours', [6, 7.5, 5, 8, 4]),
];
final List<BacklitChartSeries> _three = [
  _series('Design', [3, 4, null, 5, 3]),
  _series('Meetings', [2, 1, 3, 2, 1.5]),
  _series('Mail', [1, 1.5, 0, 0.5, -1]),
];

const List<BacklitPieSlice> _spending = [
  BacklitPieSlice(label: 'Rent', value: 1200),
  BacklitPieSlice(label: 'Food', value: 430),
  BacklitPieSlice(label: 'Travel', value: 210),
];

BacklitBarChart _bars({
  BacklitChartPointRef? highlighted,
  ValueChanged<BacklitChartPointRef?>? onActivePointChanged,
  VoidCallback? onShowTable,
  BacklitStyle? style,
}) => BacklitBarChart(
  semanticLabel: 'Hours this week',
  categories: _days,
  valueFormat: _hours,
  series: _one,
  highlighted: highlighted,
  onActivePointChanged: onActivePointChanged,
  onShowTable: onShowTable,
  style: style,
);

BacklitHeatmap _heatmap({ValueChanged<BacklitHeatmapCell?>? onActive}) =>
    BacklitHeatmap(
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

/// How far to the right the one lit piece of [chart] stands, from 0 to 1.
double _along(WidgetTester tester, Type chart) {
  final box = tester.getRect(find.byType(chart));
  return (tester.getCenter(lit).dx - box.left) / box.width;
}

void main() {
  loadTheLight();

  buildsEverywhere({
    'A line chart': () => BacklitLineChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _one,
    ),
    'A line chart of numbers': () => const BacklitLineChart(
      semanticLabel: 'Speed',
      series: [
        BacklitChartSeries(
          label: 'Speed',
          points: [
            BacklitChartPoint(0, 1000),
            BacklitChartPoint(120, 1400),
            BacklitChartPoint(260, 1250),
          ],
        ),
      ],
    ),
    'A line chart of days': () => BacklitLineChart(
      semanticLabel: 'Weight',
      xAxis: BacklitChartXAxis.time,
      series: [
        BacklitChartSeries(
          label: 'Weight',
          points: [
            BacklitChartPoint.time(DateTime(2026, 3), 71),
            BacklitChartPoint.time(DateTime(2026, 4), 70.2),
            BacklitChartPoint.time(DateTime(2026, 6), 69.5),
          ],
        ),
      ],
    ),
    'A line chart with a gap': () => BacklitLineChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _three,
      highlighted: const BacklitChartPointRef(1, 2),
    ),
    'An area chart': () => BacklitAreaChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _three,
      highlighted: const BacklitChartPointRef(0, 4),
    ),
    'A bar chart': () => _bars(highlighted: const BacklitChartPointRef(0, 1)),
    'A bar chart of three': () => BacklitBarChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _three,
    ),
    'A bar chart in rows': () => BacklitBarChart(
      semanticLabel: 'Hours by project',
      horizontal: true,
      categories: const ['Website', 'Prints for the hallway', 'Budget'],
      series: [
        _series('Hours', [14, 9, 6.5]),
      ],
      highlighted: const BacklitChartPointRef(0, 0),
    ),
    'A scatter chart': () => BacklitScatterChart(
      semanticLabel: 'Sleep',
      series: _three,
      highlighted: const BacklitChartPointRef(1, 2),
    ),
    'A chart without values': () => const BacklitLineChart(
      semanticLabel: 'Hours',
      series: [BacklitChartSeries(label: 'Hours', points: [])],
    ),
    'A donut chart': () => const BacklitDonutChart(
      semanticLabel: 'Spending',
      slices: _spending,
      center: Text('1,840'),
      highlighted: 1,
    ),
    'A donut of one slice': () => const BacklitDonutChart(
      semanticLabel: 'Spending',
      slices: [BacklitPieSlice(label: 'Rent', value: 1)],
      highlighted: 0,
    ),
    'A donut with nothing in it': () =>
        const BacklitDonutChart(semanticLabel: 'Spending', slices: []),
    'A heatmap': _heatmap,
    'A gauge': () => const BacklitGauge(
      value: 0.7,
      semanticLabel: 'Storage',
      label: Text('of 512 GB'),
    ),
    'A small gauge': () => const BacklitGauge(
      value: 1240,
      max: 2000,
      size: 72,
      semanticLabel: 'Speed',
      valueFormat: BacklitChartValueFormat(suffix: ' rpm'),
    ),
    'A sparkline': () => const BacklitSparkline(values: [3, 4, 2, 6]),
    'A sparkline of one value': () => const BacklitSparkline(values: [3]),
    'A stat': () => const BacklitStat(
      label: 'Visits to the shop in the old town',
      value: '1,284,000',
      change: '12%',
      trend: BacklitStatTrend.up,
      comparison: 'than in the same week of last year',
      footnote: 'Without those of the team',
      history: [820, 940, 910, 1080],
    ),
  });

  group('At rest', () {
    for (final MapEntry(key: name, value: build) in <String, Widget Function()>{
      'a line chart': () => BacklitLineChart(
        semanticLabel: 'Hours',
        categories: _days,
        series: _three,
      ),
      'a bar chart': _bars,
      'a scatter chart': () =>
          BacklitScatterChart(semanticLabel: 'Hours', series: _three),
      'a donut chart': () =>
          const BacklitDonutChart(semanticLabel: 'Spending', slices: _spending),
      'a heatmap': _heatmap,
    }.entries) {
      testWidgets('$name has no lamp on', (tester) async {
        await show(tester, build());
        expect(lit, findsNothing);
      });
    }

    testWidgets('the light is in the highlighted column', (tester) async {
      await show(tester, _bars(highlighted: const BacklitChartPointRef(0, 4)));
      expect((await colour(tester)).most, greaterThan(60));
      expect(_along(tester, BacklitBarChart), greaterThan(0.7));
      await show(
        tester,
        _bars(highlighted: const BacklitChartPointRef(0, 4)),
        direction: TextDirection.rtl,
      );
      expect(_along(tester, BacklitBarChart), lessThan(0.3));
    });

    testWidgets('it stands under the highlighted point of a line', (
      tester,
    ) async {
      for (final theme in [BacklitThemeData.dark(), BacklitThemeData.light()]) {
        await show(
          tester,
          BacklitAreaChart(
            semanticLabel: 'Hours',
            categories: _days,
            series: _one,
            highlighted: const BacklitChartPointRef(0, 3),
          ),
          theme: theme,
        );
        expect((await colour(tester)).most, greaterThan(60));
        expect(_along(tester, BacklitAreaChart), greaterThan(0.6));
      }
    });

    testWidgets('without the light nothing has a colour', (tester) async {
      await show(
        tester,
        _bars(highlighted: const BacklitChartPointRef(0, 4)),
        theme: BacklitThemeData.dark(effects: BacklitEffects.plain),
      );
      expect((await colour(tester)).most, lessThan(12));
    });

    testWidgets("a chart's own style wins over the theme's", (tester) async {
      await show(
        tester,
        _bars(
          highlighted: const BacklitChartPointRef(0, 4),
          style: const BacklitEffects(light: 1).asStyle(),
        ),
        theme: BacklitThemeData.dark(
          chartStyle: BacklitEffects.plain.asStyle(),
        ),
      );
      expect((await colour(tester)).most, greaterThan(60));
    });
  });

  group('A chart of columns', () {
    testWidgets('says the value under a pointer', (tester) async {
      final seen = <BacklitChartPointRef?>[];
      await show(tester, _bars(onActivePointChanged: seen.add));
      final box = tester.getRect(find.byType(BacklitBarChart));
      final mouse = await _mouse(tester, Offset(box.right - 20, box.center.dy));
      expect(seen.last, const BacklitChartPointRef(0, 4));
      expect(find.text('Fri'), findsOneWidget);
      expect(find.text('4 h'), findsOneWidget);
      expect((await colour(tester)).most, greaterThan(60));
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(seen.last, isNull);
      expect(find.text('4 h'), findsNothing);
    });

    testWidgets('keeps a tapped point until the next tap', (tester) async {
      await show(tester, _bars());
      final box = tester.getRect(find.byType(BacklitBarChart));
      await tester.tapAt(Offset(box.right - 20, box.center.dy));
      await tester.pumpAndSettle();
      expect(find.text('4 h'), findsOneWidget);
      await tester.tapAt(Offset(box.center.dx, box.bottom + 60));
      await tester.pumpAndSettle();
      expect(find.text('4 h'), findsNothing);
    });

    testWidgets('goes from point to point by the keys', (tester) async {
      final seen = <BacklitChartPointRef?>[];
      await show(tester, _bars(onActivePointChanged: seen.add));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(seen.last, const BacklitChartPointRef(0, 1));
      expect(find.text('7.5 h'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(seen.last, isNull);
    });

    testWidgets('runs from the right where the words do', (tester) async {
      final seen = <BacklitChartPointRef?>[];
      await show(
        tester,
        _bars(onActivePointChanged: seen.add),
        direction: TextDirection.rtl,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(seen.last, const BacklitChartPointRef(0, 1));
      final box = tester.getRect(find.byType(BacklitBarChart));
      await _mouse(tester, Offset(box.left + 20, box.center.dy));
      expect(seen.last, const BacklitChartPointRef(0, 4));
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
        BacklitBarChart(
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
      return tester.getSize(find.byType(BacklitBarChart)).height;
    }

    final short = await height('Prints');
    expect(await height('Prints for the hallway'), greaterThan(short + 40));
  });

  testWidgets('A chart without values says so', (tester) async {
    await show(
      tester,
      const BacklitBarChart(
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
      BacklitDonutChart(
        semanticLabel: 'Spending',
        slices: _spending,
        legend: false,
        center: const Text('All'),
        onActiveSliceChanged: seen.add,
      ),
    );
    expect(find.text('All'), findsOneWidget);
    final box = tester.getRect(find.byType(BacklitDonutChart));
    await _mouse(tester, box.centerRight - const Offset(10, 0));
    expect(seen.last, 0);
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('1,200'), findsOneWidget);
    expect(find.text('All'), findsNothing);
    expect((await colour(tester)).most, greaterThan(40));
  });

  testWidgets('A heatmap picks a cell by a tap and by the keys', (
    tester,
  ) async {
    final seen = <BacklitHeatmapCell?>[];
    await show(tester, _heatmap(onActive: seen.add));
    final box = tester.getRect(find.byType(BacklitHeatmap));
    await tester.tapAt(box.topRight + const Offset(-20, 14));
    await tester.pumpAndSettle();
    expect(seen.last, const BacklitHeatmapCell(0, 2));
    expect(find.text('6'), findsOneWidget);
    // The cell, and what is read there.
    expect(lit, findsNWidgets(2));
    await tester.tapAt(box.bottomCenter + const Offset(0, 60));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    final first = seen.last!;
    expect(first.row, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(seen.last, BacklitHeatmapCell(1, first.column));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(seen.last, isNull);
  });

  group('A gauge', () {
    testWidgets('is full of light up to its value', (tester) async {
      await show(tester, const BacklitGauge(value: 0.5));
      expect(find.text('50%'), findsOneWidget);
      final full = await colour(tester);
      expect(full.most, greaterThan(60));
      expect(full.at, lessThan(0.5));
      await show(
        tester,
        const BacklitGauge(value: 0.5),
        direction: TextDirection.rtl,
      );
      expect((await colour(tester)).at, greaterThan(0.5));
      await show(
        tester,
        const BacklitGauge(value: 0.7),
        theme: BacklitThemeData.dark(effects: BacklitEffects.plain),
      );
      expect((await colour(tester)).most, lessThan(12));
    });

    testWidgets('is red where the reading is wrong, without light too', (
      tester,
    ) async {
      await show(
        tester,
        const BacklitGauge(
          value: 0.95,
          low: 0.3,
          high: 0.8,
          optimum: 0.1,
          semanticLabel: 'Load',
        ),
        theme: BacklitThemeData.dark(effects: BacklitEffects.plain),
      );
      final reading = tester.widget<Text>(find.text('95%'));
      expect(reading.style!.color, BacklitColors.dark.danger);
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
          BacklitSparkline(values: [1, 3, 2], semanticLabel: 'Rising'),
          BacklitSparkline(values: [1, 3, 2]),
        ],
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Rising')),
      isSemantics(isImage: true),
    );
    expect((await colour(tester)).most, lessThan(12));
  });

  testWidgets('A stat says whether a change is good', (tester) async {
    for (final (good, ink) in [
      (true, BacklitColors.dark.success),
      (false, BacklitColors.dark.danger),
    ]) {
      await show(
        tester,
        BacklitStat(
          label: 'Waiting',
          value: '3.4 min',
          change: '0.6 min',
          trend: BacklitStatTrend.up,
          increaseIsPositive: good,
        ),
      );
      final moved = tester.widget<Text>(find.textContaining('+0.6 min'));
      expect(moved.style!.color, ink);
    }
    expect(find.bySemanticsLabel(RegExp('Waiting')), findsOne);
  });
}
