import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

import 'support.dart';

const List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
const _hours = AuroraChartValueFormat(suffix: ' h');

AuroraChartSeries _series(String label, List<double?> values) =>
    AuroraChartSeries(
      label: label,
      points: [
        for (final (i, y) in values.indexed) AuroraChartPoint(i.toDouble(), y),
      ],
    );

final List<AuroraChartSeries> _one = [
  _series('Hours', [6, 7.5, 5, 8, 4]),
];
final List<AuroraChartSeries> _three = [
  _series('Design', [3, 4, null, 5, 3]),
  _series('Meetings', [2, 1, 3, 2, 1.5]),
  _series('Mail', [1, 1.5, 0, 0.5, -1]),
];

const List<AuroraPieSlice> _spending = [
  AuroraPieSlice(label: 'Rent', value: 1200),
  AuroraPieSlice(label: 'Food', value: 430),
  AuroraPieSlice(label: 'Travel', value: 210),
];

AuroraBarChart _bars({
  AuroraChartPointRef? highlighted,
  ValueChanged<AuroraChartPointRef?>? onActivePointChanged,
  VoidCallback? onShowTable,
  AuroraStyle? style,
}) => AuroraBarChart(
  semanticLabel: 'Hours this week',
  categories: _days,
  valueFormat: _hours,
  series: _one,
  highlighted: highlighted,
  onActivePointChanged: onActivePointChanged,
  onShowTable: onShowTable,
  style: style,
);

AuroraHeatmap _heatmap({ValueChanged<AuroraHeatmapCell?>? onActive}) =>
    AuroraHeatmap(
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
  loadTheLight();

  buildsEverywhere({
    'A line chart': () => AuroraLineChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _one,
    ),
    'A line chart of numbers': () => const AuroraLineChart(
      semanticLabel: 'Speed',
      series: [
        AuroraChartSeries(
          label: 'Speed',
          points: [
            AuroraChartPoint(0, 1000),
            AuroraChartPoint(120, 1400),
            AuroraChartPoint(260, 1250),
          ],
        ),
      ],
    ),
    'A line chart of days': () => AuroraLineChart(
      semanticLabel: 'Weight',
      xAxis: AuroraChartXAxis.time,
      series: [
        AuroraChartSeries(
          label: 'Weight',
          points: [
            AuroraChartPoint.time(DateTime(2026, 3), 71),
            AuroraChartPoint.time(DateTime(2026, 4), 70.2),
            AuroraChartPoint.time(DateTime(2026, 6), 69.5),
          ],
        ),
      ],
    ),
    'A line chart with a gap': () => AuroraLineChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _three,
      highlighted: const AuroraChartPointRef(1, 2),
    ),
    'An area chart': () => AuroraAreaChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _three,
      highlighted: const AuroraChartPointRef(0, 4),
    ),
    'A bar chart': () => _bars(highlighted: const AuroraChartPointRef(0, 1)),
    'A bar chart of three': () => AuroraBarChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _three,
    ),
    'A bar chart in rows': () => AuroraBarChart(
      semanticLabel: 'Hours by project',
      horizontal: true,
      categories: const ['Website', 'Prints for the hallway', 'Budget'],
      series: [
        _series('Hours', [14, 9, 6.5]),
      ],
      highlighted: const AuroraChartPointRef(0, 0),
    ),
    'A scatter chart': () => AuroraScatterChart(
      semanticLabel: 'Sleep',
      series: _three,
      highlighted: const AuroraChartPointRef(1, 2),
    ),
    'A chart without values': () => const AuroraLineChart(
      semanticLabel: 'Hours',
      series: [AuroraChartSeries(label: 'Hours', points: [])],
    ),
    'A donut chart': () => const AuroraDonutChart(
      semanticLabel: 'Spending',
      slices: _spending,
      center: Text('1,840'),
      highlighted: 1,
    ),
    'A donut of one slice': () => const AuroraDonutChart(
      semanticLabel: 'Spending',
      slices: [AuroraPieSlice(label: 'Rent', value: 1)],
      highlighted: 0,
    ),
    'A donut with nothing in it': () =>
        const AuroraDonutChart(semanticLabel: 'Spending', slices: []),
    'A heatmap': _heatmap,
    'A gauge': () => const AuroraGauge(
      value: 0.7,
      semanticLabel: 'Storage',
      label: Text('of 512 GB'),
    ),
    'A small gauge': () => const AuroraGauge(
      value: 1240,
      max: 2000,
      size: 72,
      semanticLabel: 'Speed',
      valueFormat: AuroraChartValueFormat(suffix: ' rpm'),
    ),
    'A sparkline': () => const AuroraSparkline(values: [3, 4, 2, 6]),
    'A sparkline of one value': () => const AuroraSparkline(values: [3]),
    'A stat': () => const AuroraStat(
      label: 'Visits to the shop in the old town',
      value: '1,284,000',
      change: '12%',
      trend: AuroraStatTrend.up,
      comparison: 'than in the same week of last year',
      footnote: 'Without those of the team',
      history: [820, 940, 910, 1080],
    ),
  });

  group('At rest', () {
    for (final MapEntry(key: name, value: build) in <String, Widget Function()>{
      'a line chart': () => AuroraLineChart(
        semanticLabel: 'Hours',
        categories: _days,
        series: _three,
      ),
      'a bar chart': _bars,
      'a scatter chart': () =>
          AuroraScatterChart(semanticLabel: 'Hours', series: _three),
      'a donut chart': () =>
          const AuroraDonutChart(semanticLabel: 'Spending', slices: _spending),
      'a heatmap': _heatmap,
    }.entries) {
      testWidgets('$name is grey', (tester) async {
        await show(tester, build());
        expect((await colour(tester)).most, lessThan(12));
      });
    }

    testWidgets('the light is in the highlighted column', (tester) async {
      await show(tester, _bars(highlighted: const AuroraChartPointRef(0, 4)));
      final last = await colour(tester);
      expect(last.most, greaterThan(60));
      expect(last.at, greaterThan(0.7));
      await show(
        tester,
        _bars(highlighted: const AuroraChartPointRef(0, 4)),
        direction: TextDirection.rtl,
      );
      expect((await colour(tester)).at, lessThan(0.3));
    });

    testWidgets('it stands under the highlighted point of a line', (
      tester,
    ) async {
      for (final theme in [AuroraThemeData.dark(), AuroraThemeData.light()]) {
        await show(
          tester,
          AuroraAreaChart(
            semanticLabel: 'Hours',
            categories: _days,
            series: _one,
            highlighted: const AuroraChartPointRef(0, 3),
          ),
          theme: theme,
        );
        final lit = await colour(tester);
        expect(lit.most, greaterThan(60));
        expect(lit.at, greaterThan(0.6));
      }
    });

    testWidgets('without the light nothing has a colour', (tester) async {
      await show(
        tester,
        _bars(highlighted: const AuroraChartPointRef(0, 4)),
        theme: AuroraThemeData.dark(effects: AuroraEffects.plain),
      );
      expect((await colour(tester)).most, lessThan(12));
    });

    testWidgets("a chart's own style wins over the theme's", (tester) async {
      await show(
        tester,
        _bars(
          highlighted: const AuroraChartPointRef(0, 4),
          style: const AuroraEffects(light: 1).asStyle(),
        ),
        theme: AuroraThemeData.dark(chartStyle: AuroraEffects.plain.asStyle()),
      );
      expect((await colour(tester)).most, greaterThan(60));
    });
  });

  group('A chart of columns', () {
    testWidgets('says the value under a pointer', (tester) async {
      final seen = <AuroraChartPointRef?>[];
      await show(tester, _bars(onActivePointChanged: seen.add));
      final box = tester.getRect(find.byType(AuroraBarChart));
      final mouse = await _mouse(tester, Offset(box.right - 20, box.center.dy));
      expect(seen.last, const AuroraChartPointRef(0, 4));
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
      final box = tester.getRect(find.byType(AuroraBarChart));
      await tester.tapAt(Offset(box.right - 20, box.center.dy));
      await tester.pumpAndSettle();
      expect(find.text('4 h'), findsOneWidget);
      await tester.tapAt(Offset(box.center.dx, box.bottom + 60));
      await tester.pumpAndSettle();
      expect(find.text('4 h'), findsNothing);
    });

    testWidgets('goes from point to point by the keys', (tester) async {
      final seen = <AuroraChartPointRef?>[];
      await show(tester, _bars(onActivePointChanged: seen.add));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(seen.last, const AuroraChartPointRef(0, 1));
      expect(find.text('7.5 h'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(seen.last, isNull);
    });

    testWidgets('runs from the right where the words do', (tester) async {
      final seen = <AuroraChartPointRef?>[];
      await show(
        tester,
        _bars(onActivePointChanged: seen.add),
        direction: TextDirection.rtl,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(seen.last, const AuroraChartPointRef(0, 1));
      final box = tester.getRect(find.byType(AuroraBarChart));
      await _mouse(tester, Offset(box.left + 20, box.center.dy));
      expect(seen.last, const AuroraChartPointRef(0, 4));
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
        AuroraBarChart(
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
      return tester.getSize(find.byType(AuroraBarChart)).height;
    }

    final short = await height('Prints');
    expect(await height('Prints for the hallway'), greaterThan(short + 40));
  });

  testWidgets('A chart without values says so', (tester) async {
    await show(
      tester,
      const AuroraBarChart(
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
      AuroraDonutChart(
        semanticLabel: 'Spending',
        slices: _spending,
        legend: false,
        center: const Text('All'),
        onActiveSliceChanged: seen.add,
      ),
    );
    expect(find.text('All'), findsOneWidget);
    final box = tester.getRect(find.byType(AuroraDonutChart));
    await _mouse(tester, box.centerRight - const Offset(10, 0));
    expect(seen.last, 0);
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('1,200'), findsOneWidget);
    expect(find.text('All'), findsNothing);
    expect((await colour(tester)).most, greaterThan(60));
  });

  testWidgets('A heatmap picks a cell by a tap and by the keys', (
    tester,
  ) async {
    final seen = <AuroraHeatmapCell?>[];
    await show(tester, _heatmap(onActive: seen.add));
    final box = tester.getRect(find.byType(AuroraHeatmap));
    await tester.tapAt(box.topRight + const Offset(-20, 14));
    await tester.pumpAndSettle();
    expect(seen.last, const AuroraHeatmapCell(0, 2));
    expect(find.text('6'), findsOneWidget);
    expect((await colour(tester)).most, greaterThan(60));
    await tester.tapAt(box.bottomCenter + const Offset(0, 60));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    final first = seen.last!;
    expect(first.row, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(seen.last, AuroraHeatmapCell(1, first.column));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(seen.last, isNull);
  });

  testWidgets('A lit cell keeps the grey of its value', (tester) async {
    for (final theme in [AuroraThemeData.dark(), AuroraThemeData.light()]) {
      Widget map(AuroraHeatmapCell? highlighted) => AuroraHeatmap(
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
      final box = tester.getRect(find.byType(AuroraHeatmap));
      final cell = box.topRight + const Offset(-24, 14);
      final rest = await pixel(tester, cell);
      await show(tester, map(const AuroraHeatmapCell(0, 2)), theme: theme);
      final lit = await pixel(tester, cell);
      expect((lit.r - rest.r).abs(), lessThan(0.05));
      expect((lit.g - rest.g).abs(), lessThan(0.05));
      expect((lit.b - rest.b).abs(), lessThan(0.05));
      expect((await colour(tester)).most, greaterThan(60));
    }
  });

  group('A gauge', () {
    testWidgets('is cut where the reading begins to be low or high', (
      tester,
    ) async {
      await show(tester, const AuroraGauge(value: 0.1));
      final box = tester.getRect(find.byType(CustomPaint).last);
      final top = Offset(box.center.dx, box.top + 4);
      expect(await pixel(tester, top), isNot(AuroraColors.dark.ground));
      await show(tester, const AuroraGauge(value: 0.1, high: 0.5));
      final cut = await pixel(tester, top);
      expect(cut.a, lessThan(0.4));
    });

    testWidgets('has the light at the end of its value', (tester) async {
      await show(tester, const AuroraGauge(value: 0.7));
      expect(find.text('70%'), findsOneWidget);
      final lit = await colour(tester);
      expect(lit.most, greaterThan(60));
      expect(lit.at, greaterThan(0.5));
      await show(
        tester,
        const AuroraGauge(value: 0.7),
        direction: TextDirection.rtl,
      );
      expect((await colour(tester)).at, lessThan(0.5));
      await show(
        tester,
        const AuroraGauge(value: 0.7),
        theme: AuroraThemeData.dark(effects: AuroraEffects.plain),
      );
      expect((await colour(tester)).most, lessThan(12));
    });

    testWidgets('is red where the reading is wrong, without light too', (
      tester,
    ) async {
      await show(
        tester,
        const AuroraGauge(
          value: 0.95,
          low: 0.3,
          high: 0.8,
          optimum: 0.1,
          semanticLabel: 'Load',
        ),
        theme: AuroraThemeData.dark(effects: AuroraEffects.plain),
      );
      final reading = tester.widget<Text>(find.text('95%'));
      expect(reading.style!.color, AuroraColors.dark.danger);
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
          AuroraSparkline(values: [1, 3, 2], semanticLabel: 'Rising'),
          AuroraSparkline(values: [1, 3, 2]),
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
      (true, AuroraColors.dark.success),
      (false, AuroraColors.dark.danger),
    ]) {
      await show(
        tester,
        AuroraStat(
          label: 'Waiting',
          value: '3.4 min',
          change: '0.6 min',
          trend: AuroraStatTrend.up,
          increaseIsPositive: good,
        ),
      );
      final moved = tester.widget<Text>(find.textContaining('+0.6 min'));
      expect(moved.style!.color, ink);
    }
    expect(find.bySemanticsLabel(RegExp('Waiting')), findsOne);
  });
}
