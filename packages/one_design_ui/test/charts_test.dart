import 'dart:ui' show Paragraph;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

import 'support.dart';

const List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
const _hours = OneChartValueFormat(suffix: ' h');

OneChartSeries _series(String label, List<double?> values) => OneChartSeries(
  label: label,
  points: [for (final (i, y) in values.indexed) OneChartPoint(i.toDouble(), y)],
);

final List<OneChartSeries> _one = [
  _series('Hours', [6, 7.5, 5, 8, 4]),
];
final List<OneChartSeries> _three = [
  _series('Design', [3, 4, null, 5, 3]),
  _series('Meetings', [2, 1, 3, 2, 1.5]),
  _series('Mail', [1, 1.5, 0, 0.5, -1]),
];

const List<OnePieSlice> _spending = [
  OnePieSlice(label: 'Rent', value: 1200),
  OnePieSlice(label: 'Food', value: 430),
  OnePieSlice(label: 'Travel', value: 210),
];

OneBarChart _bars({
  OneChartPointRef? highlighted,
  ValueChanged<OneChartPointRef?>? onActivePointChanged,
  VoidCallback? onShowTable,
  OneStyle? style,
}) => OneBarChart(
  semanticLabel: 'Hours this week',
  categories: _days,
  valueFormat: _hours,
  series: _one,
  highlighted: highlighted,
  onActivePointChanged: onActivePointChanged,
  onShowTable: onShowTable,
  style: style,
);

OneHeatmap _heatmap({ValueChanged<OneHeatmapCell?>? onActive}) => OneHeatmap(
  semanticLabel: 'Visits',
  rowLabels: const ['Mon', 'Tue'],
  columnLabels: const ['9', '12', '15'],
  values: const [
    [2, 8, 6],
    [4, null, 7],
  ],
  onActiveCellChanged: onActive,
);

// Remembers from where to where each piece of text runs. A painter throws its
// text away once it is drawn, so it is measured on the spot.
class _WordsCanvas extends TestRecordingCanvas {
  final List<(double, double)> words = [];
  final List<double> _before = [];
  double _at = 0;

  @override
  void save() {
    _before.add(_at);
    super.save();
  }

  @override
  void saveLayer(Rect? bounds, Paint paint) {
    _before.add(_at);
    super.saveLayer(bounds, paint);
  }

  @override
  void restore() {
    _at = _before.removeLast();
    super.restore();
  }

  @override
  void translate(double dx, double dy) => _at += dx;

  @override
  void drawParagraph(Paragraph paragraph, Offset offset) {
    final from = _at + offset.dx;
    words.add((from, from + paragraph.longestLine));
  }
}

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
        OneLineChart(semanticLabel: 'Hours', categories: _days, series: _one),
    'A line chart of numbers': () => const OneLineChart(
      semanticLabel: 'Speed',
      series: [
        OneChartSeries(
          label: 'Speed',
          points: [
            OneChartPoint(0, 1000),
            OneChartPoint(120, 1400),
            OneChartPoint(260, 1250),
          ],
        ),
      ],
    ),
    'A line chart of days': () => OneLineChart(
      semanticLabel: 'Weight',
      xAxis: OneChartXAxis.time,
      series: [
        OneChartSeries(
          label: 'Weight',
          points: [
            OneChartPoint.time(DateTime(2026, 3), 71),
            OneChartPoint.time(DateTime(2026, 4), 70.2),
            OneChartPoint.time(DateTime(2026, 6), 69.5),
          ],
        ),
      ],
    ),
    'A line chart with a gap': () => OneLineChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _three,
      highlighted: const OneChartPointRef(1, 2),
    ),
    'An area chart': () => OneAreaChart(
      semanticLabel: 'Hours',
      categories: _days,
      series: _three,
      highlighted: const OneChartPointRef(0, 4),
    ),
    'A bar chart': () => _bars(highlighted: const OneChartPointRef(0, 1)),
    'A bar chart of three': () =>
        OneBarChart(semanticLabel: 'Hours', categories: _days, series: _three),
    'A bar chart in rows': () => OneBarChart(
      semanticLabel: 'Hours by project',
      horizontal: true,
      categories: const ['Website', 'Prints for the hallway', 'Budget'],
      series: [
        _series('Hours', [14, 9, 6.5]),
      ],
      highlighted: const OneChartPointRef(0, 0),
    ),
    'A scatter chart': () => OneScatterChart(
      semanticLabel: 'Sleep',
      series: _three,
      highlighted: const OneChartPointRef(1, 2),
    ),
    'A chart without values': () => const OneLineChart(
      semanticLabel: 'Hours',
      series: [OneChartSeries(label: 'Hours', points: [])],
    ),
    'A donut chart': () => const OneDonutChart(
      semanticLabel: 'Spending',
      slices: _spending,
      center: Text('1,840'),
      highlighted: 1,
    ),
    'A donut of one slice': () => const OneDonutChart(
      semanticLabel: 'Spending',
      slices: [OnePieSlice(label: 'Rent', value: 1)],
      highlighted: 0,
    ),
    'A donut with nothing in it': () =>
        const OneDonutChart(semanticLabel: 'Spending', slices: []),
    'A heatmap': _heatmap,
    'A gauge': () => const OneGauge(
      value: 0.7,
      semanticLabel: 'Storage',
      label: Text('of 512 GB'),
    ),
    'A small gauge': () => const OneGauge(
      value: 1240,
      max: 2000,
      size: 72,
      semanticLabel: 'Speed',
      valueFormat: OneChartValueFormat(suffix: ' rpm'),
    ),
    'A sparkline': () => const OneSparkline(values: [3, 4, 2, 6]),
    'A sparkline of one value': () => const OneSparkline(values: [3]),
    'A stat': () => const OneStat(
      label: 'Visits to the shop in the old town',
      value: '1,284,000',
      change: '12%',
      trend: OneStatTrend.up,
      comparison: 'than in the same week of last year',
      footnote: 'Without those of the team',
      history: [820, 940, 910, 1080],
    ),
  });

  group('A chart of columns', () {
    testWidgets('says the value under a pointer', (tester) async {
      final seen = <OneChartPointRef?>[];
      await show(tester, _bars(onActivePointChanged: seen.add));
      final box = tester.getRect(find.byType(OneBarChart));
      final mouse = await _mouse(tester, Offset(box.right - 48, box.center.dy));
      expect(seen.last, const OneChartPointRef(0, 4));
      expect(find.text('4 h'), findsOneWidget);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(seen.last, isNull);
      expect(find.text('4 h'), findsNothing);
    });

    testWidgets('keeps a tapped point until the next tap', (tester) async {
      await show(tester, _bars());
      final box = tester.getRect(find.byType(OneBarChart));
      await tester.tapAt(Offset(box.right - 48, box.center.dy));
      await tester.pumpAndSettle();
      expect(find.text('4 h'), findsOneWidget);
      await tester.tapAt(Offset(box.center.dx, box.bottom + 60));
      await tester.pumpAndSettle();
      expect(find.text('4 h'), findsNothing);
    });

    testWidgets('goes from point to point by the keys', (tester) async {
      final seen = <OneChartPointRef?>[];
      await show(tester, _bars(onActivePointChanged: seen.add));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(seen.last, const OneChartPointRef(0, 1));
      expect(find.text('7.5 h'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(seen.last, isNull);
    });

    testWidgets('runs from the right where the words do', (tester) async {
      final seen = <OneChartPointRef?>[];
      await show(
        tester,
        _bars(onActivePointChanged: seen.add),
        direction: TextDirection.rtl,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(seen.last, const OneChartPointRef(0, 1));
      final box = tester.getRect(find.byType(OneBarChart));
      await _mouse(tester, Offset(box.left + 48, box.center.dy));
      expect(seen.last, const OneChartPointRef(0, 4));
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
        OneBarChart(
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
      return tester.getSize(find.byType(OneBarChart)).height;
    }

    final short = await height('Prints');
    expect(await height('Prints for the hallway'), greaterThan(short + 40));
  });

  testWidgets('Every word of a chart stands inside it', (tester) async {
    for (final direction in TextDirection.values) {
      await show(
        tester,
        OneScatterChart(
          semanticLabel: 'Age and weight',
          formatX: (age) => '${age.round()} years',
          series: const [
            OneChartSeries(
              label: 'Dogs',
              points: [OneChartPoint(1, 9), OneChartPoint(13, 18)],
            ),
          ],
        ),
        direction: direction,
      );
      final chart = find.byType(OneScatterChart);
      final width = tester.getSize(chart).width;
      final canvas = _WordsCanvas();
      tester
          .renderObject(chart)
          .paint(TestRecordingPaintingContext(canvas), Offset.zero);
      expect(canvas.words, hasLength(greaterThan(4)));
      for (final (from, to) in canvas.words) {
        expect(from, greaterThanOrEqualTo(-0.5), reason: '$direction');
        expect(to, lessThanOrEqualTo(width + 0.5), reason: '$direction');
      }
    }
  });

  testWidgets('A chart without values says so', (tester) async {
    await show(
      tester,
      const OneBarChart(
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
      OneDonutChart(
        semanticLabel: 'Spending',
        slices: _spending,
        legend: false,
        center: const Text('All'),
        onActiveSliceChanged: seen.add,
      ),
    );
    expect(find.text('All'), findsOneWidget);
    final box = tester.getRect(find.byType(OneDonutChart));
    await _mouse(tester, box.centerRight - const Offset(10, 0));
    expect(seen.last, 0);
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('1,200'), findsOneWidget);
    expect(find.text('All'), findsNothing);
  });

  testWidgets('A heatmap picks a cell by a tap and by the keys', (
    tester,
  ) async {
    final seen = <OneHeatmapCell?>[];
    await show(tester, _heatmap(onActive: seen.add));
    final box = tester.getRect(find.byType(OneHeatmap));
    await tester.tapAt(box.topRight + const Offset(-20, 14));
    await tester.pumpAndSettle();
    expect(seen.last, const OneHeatmapCell(0, 2));
    expect(find.text('6'), findsOneWidget);
    await tester.tapAt(box.bottomCenter + const Offset(0, 60));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    final first = seen.last!;
    expect(first.row, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(seen.last, OneHeatmapCell(1, first.column));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(seen.last, isNull);
  });

  group('A gauge', () {
    testWidgets('says its reading', (tester) async {
      await show(tester, const OneGauge(value: 0.7, semanticLabel: 'Storage'));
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
          OneSparkline(values: [1, 3, 2], semanticLabel: 'Rising'),
          OneSparkline(values: [1, 3, 2]),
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
      (true, OneColors.light.success),
      (false, OneColors.light.danger),
    ]) {
      await show(
        tester,
        OneStat(
          label: 'Waiting',
          value: '3.4 min',
          change: '0.6 min',
          trend: OneStatTrend.up,
          increaseIsPositive: good,
        ),
      );
      final moved = tester.widget<Text>(find.textContaining('+0.6 min'));
      expect(moved.style!.color, ink);
    }
    expect(find.bySemanticsLabel(RegExp('Waiting')), findsOne);
  });
}
