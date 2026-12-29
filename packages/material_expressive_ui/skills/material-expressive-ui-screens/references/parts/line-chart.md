# Line chart: `ExpressiveLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`ExpressiveBarChart`](bar-chart.md) for a few separate amounts.
- [`ExpressiveAreaChart`](area-chart.md) for an amount that adds up.
- [`ExpressiveSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`ExpressiveLineChart(…)`

- `required List<ExpressiveChartPoint> points`: Labelled values in display order.
- `int? highlight`: The point marked (today), if any.
- `double aspectRatio = 2`: Controls the width relative to the plot height.
- `String? semanticLabel`: Overrides the spoken description that the chart builds from its labelled values.
- `ExpressiveChartDomain domain = const ExpressiveChartDomain.data()`: The y axis: scaled to the data by default.
- `ExpressiveChartLabels labels = ExpressiveChartLabels.sparse`: Which x labels show.
- `double? span`: The time the x axis spans, for points with an `at`.
- `List<ExpressiveChartTick>? ticks`: The x labels of a timed axis.
- `String? emptyLabel`: What the empty stretch before the first point says.
- `ExpressiveChartBand? band`: A usual range under the line.
- `ExpressiveChartTarget? target`: A goal's dotted line.
- `Color? color`: The series' colour; `primary` when null.
- `bool loading = false`: Whether the plot is a skeleton while the data loads.
- `RawChartInteraction? interaction`: How a touch and a click reach the chart; null picks for where it stands (`ExpressiveChart.interaction`).
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`ExpressiveChartBand(low, high, …)`

- `double low`: The band's lower value.
- `double high`: The band's upper value.
- `required String label`: Its name, in a paired chart's legend and to a screen reader: `Your target`.
- `Color? color`: The range's fill: the theme's `ExpressiveChartColors.band` when null, else its `primaryContainer`.

`ExpressiveChartDomain.zero()`

`ExpressiveChartDomain.data(…)`: The values' range, padded each side by `padding` of it (a flat series gets ±1), snapped outward to round steps. Also takes `double padding = 0.1`, `double? step`.

`ExpressiveChartDomain.fixed(…)`: `min` to `max`, widened to the values at `step` (a round step about four high when null). Also takes `double min`, `double max`, `double? step`.

`ExpressiveChartLabels`: `all`, `sparse`, `none`, `plain`

`ExpressiveChartPoint(label, value, …)`

- `String label`: The axis label.
- `double value`: The value (≥ 0 on a zero domain).
- `double? at`: Where the point stands on the x axis, in the unit of the chart's `span` (days from the range's start, say: a reading at 8 PM stands at 8 PM of its day); by its index when null.
- `Color? color`: The point's own colour on a line (the status its value is in: a score under its goal in an amber, a pulse in its zone's colour), drawing its dot and the segment that ends at it; the series' colour when null.

`ExpressiveChartTarget(value, …)`

- `double value`: Where the goal stands.
- `required String label`: What it is called: `Goal`.

`ExpressiveChartTick(at, label)`

- `double at`: Where the label stands.
- `String label`: What it says.

Used with it: [`ExpressiveFilledButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});
  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get balances =>
      alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · daily balance'),
          const SizedBox(height: 12),
          ExpressiveLineChart(
            points: [
              for (var i = 0; i < balances.length; i++)
                ExpressiveChartPoint('Day ${i + 1}', balances[i]),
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
