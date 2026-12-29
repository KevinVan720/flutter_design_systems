# Sparkline: `ExpressiveSparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`ExpressiveLineChart`](line-chart.md) when people need to read the values.
- [`ExpressiveStat`](stat-tile.md) for the figure itself.

## How it is made

`ExpressiveSparkline(…)`

- `required List<ExpressiveChartPoint> points`: Daily names and measurements in chronological order.
- `double aspectRatio = 88 / 36`: Width of the small plot relative to its height.
- `Color? color`: The line's colour; `primary` when null.
- `String? semanticLabel`: What a screen reader calls the line; it then hears each value in order after the name.

## Its pieces

`ExpressiveChartPoint(label, value, …)`

- `String label`: The axis label.
- `double value`: The value (≥ 0 on a zero domain).
- `double? at`: Where the point stands on the x axis, in the unit of the chart's `span` (days from the range's start, say: a reading at 8 PM stands at 8 PM of its day); by its index when null.
- `Color? color`: The point's own colour on a line (the status its value is in: a score under its goal in an amber, a pulse in its zone's colour), drawing its dot and the segment that ends at it; the series' colour when null.

Used with it: [`ExpressiveFilledButton`](button.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ReadDailyTrend extends StatefulWidget {
  const ReadDailyTrend({super.key});
  @override
  State<ReadDailyTrend> createState() => _ReadDailyTrendState();
}

class _ReadDailyTrendState extends State<ReadDailyTrend> {
  bool alternate = false;

  String get period => alternate ? 'Week 2' : 'Week 1';

  List<double> get requests =>
      alternate ? const [9, 8, 6, 7, 4] : const [3, 5, 4, 6, 8];

  static const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$period · ${requests.first.toInt()} requests on Monday, ${requests.last.toInt()} on Friday',
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 106,
            child: ExpressiveSparkline(
              points: [
                for (var i = 0; i < requests.length; i++)
                  ExpressiveChartPoint(days[i], requests[i]),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ExpressiveFilledButton(
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
