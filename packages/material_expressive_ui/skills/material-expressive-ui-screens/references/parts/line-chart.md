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
- `int? highlight`: The index of the point that stands out; null for none.
- `double aspectRatio = 2`: Controls the width relative to the plot height.
- `String? semanticLabel`: Overrides the spoken description that the chart builds from its labelled values.
- `ExpressiveChartDomain domain = const ExpressiveChartDomain.data()`: The lowest and the highest value it shows.
- `ExpressiveChartLabels labels = ExpressiveChartLabels.sparse`: Which labels are below it.
- `double? span`: The end of the chart in the unit of `ExpressiveChartPoint.at`; the last point when null.
- `List<ExpressiveChartTick>? ticks`: The labels below it at places of their own; when null, those of the points.
- `String? emptyLabel`: A text for the space before the first point; null for none.
- `ExpressiveChartBand? band`: A range behind the line; null for none.
- `ExpressiveChartTarget? target`: A goal; null for none.
- `Color? color`: The colour of the line; when null, the theme's main colour.
- `bool loading = false`: Whether the values are still loading.
- `RawChartInteraction? interaction`: What a tap and a drag on the chart do; when null, this depends on what is around it.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month"; null for none.

## Its pieces

`ExpressiveChartBand(low, high, …)`

- `double low`: The lowest value.
- `double high`: The highest value.
- `required String label`: The name, in the legend and for a screen reader.
- `Color? color`: The colour; the theme's when null.

`ExpressiveChartDomain.zero()`

`ExpressiveChartDomain.data(…)`: From the lowest to the highest value, with some space above and below. Also takes `double padding = 0.1`, `double? step`.

`ExpressiveChartDomain.fixed(…)`: From `min` to `max`. Also takes `double min`, `double max`, `double? step`.

`ExpressiveChartLabels`: `all`, `sparse`, `none`, `plain`

`ExpressiveChartPoint(label, value, …)`

- `String label`: The label below the chart.
- `double value`: The value.
- `double? at`: Where it is along the chart, such as the hour of a day; when null, its index.
- `Color? color`: Its colour in a line chart, such as for a value that is too high; the line's when null.

`ExpressiveChartTarget(value, …)`

- `double value`: The value.
- `required String label`: The name for a screen reader.

`ExpressiveChartTick(at, label)`

- `double at`: Where it is, in the unit of `ExpressiveChartPoint.at`.
- `String label`: The label.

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
