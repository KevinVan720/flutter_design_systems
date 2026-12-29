# Pie or donut chart: `ExpressivePieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`ExpressiveBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`ExpressiveMeter`](meter.md) for one part of a whole.

## How it is made

`ExpressivePieChart(…)`

- `required List<ExpressiveChartPoint> points`: Names each category and its share of the total.
- `String? centerValue`: The total, in the hole.
- `String? centerLabel`: What the total is, under it.
- `double aspectRatio = 1`: Controls the width relative to the plot height.
- `String? semanticLabel`: Overrides the spoken description that the chart builds from its labelled values.
- `bool loading = false`: Whether the plot is a skeleton while the data loads.
- `RawChartInteraction? interaction`: How a touch and a click reach the chart; null picks for where it stands (`ExpressiveChart.interaction`).
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`ExpressiveChartPoint(label, value, …)`

- `String label`: The axis label.
- `double value`: The value (≥ 0 on a zero domain).
- `double? at`: Where the point stands on the x axis, in the unit of the chart's `span` (days from the range's start, say: a reading at 8 PM stands at 8 PM of its day); by its index when null.
- `Color? color`: The point's own colour on a line (the status its value is in: a score under its goal in an amber, a pulse in its zone's colour), drawing its dot and the segment that ends at it; the series' colour when null.

Used with it: [`ExpressiveFilledButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class CompareBudgets extends StatefulWidget {
  const CompareBudgets({super.key});
  @override
  State<CompareBudgets> createState() => _CompareBudgetsState();
}

class _CompareBudgetsState extends State<CompareBudgets> {
  bool alternate = false;

  String get period => alternate ? 'Plan B' : 'Plan A';

  List<double> get amounts =>
      alternate ? const [40, 40, 20] : const [50, 30, 20];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · budget by category'),
          const SizedBox(height: 12),
          ExpressivePieChart(
            aspectRatio: 1.6,
            points: [
              ExpressiveChartPoint('Supplies', amounts[0]),
              ExpressiveChartPoint('Travel', amounts[1]),
              ExpressiveChartPoint('Fees', amounts[2]),
            ],
          ),
          const SizedBox(height: 12),
          ExpressiveFilledButton(
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
