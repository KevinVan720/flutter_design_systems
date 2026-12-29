# Area chart: `ExpressiveAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`ExpressiveLineChart`](line-chart.md) for a value that rises and falls.
- [`ExpressiveBarChart`](bar-chart.md) for separate amounts.

## How it is made

`ExpressiveAreaChart(…)`

- `required List<ExpressiveChartPoint> points`: Labelled values in display order.
- `int? highlight`: The point marked (today), if any.
- `double aspectRatio = 2`: Controls the width relative to the plot height.
- `String? semanticLabel`: Overrides the spoken description that the chart builds from its labelled values.
- `ExpressiveChartTarget? target`: A goal's dotted line.
- `bool loading = false`: Whether the plot is a skeleton while the data loads.
- `bool tooltip = false`: Whether a pointer shows the point under it.
- `RawChartInteraction? interaction`: How a touch and a click reach the chart; null picks for where it stands (`ExpressiveChart.interaction`).
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`ExpressiveChartPoint(label, value, …)`

- `String label`: The axis label.
- `double value`: The value (≥ 0 on a zero domain).
- `double? at`: Where the point stands on the x axis, in the unit of the chart's `span` (days from the range's start, say: a reading at 8 PM stands at 8 PM of its day); by its index when null.
- `Color? color`: The point's own colour on a line (the status its value is in: a score under its goal in an amber, a pulse in its zone's colour), drawing its dot and the segment that ends at it; the series' colour when null.

`ExpressiveChartTarget(value, …)`

- `double value`: Where the goal stands.
- `required String label`: What it is called: `Goal`.

Used with it: [`ExpressiveFilledButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});
  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get totals =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · cumulative spending'),
          const SizedBox(height: 12),
          ExpressiveAreaChart(
            points: [
              for (var i = 0; i < totals.length; i++)
                ExpressiveChartPoint('Day ${i + 1}', totals[i]),
            ],
          ),
          const SizedBox(height: 12),
          ExpressiveFilledButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
