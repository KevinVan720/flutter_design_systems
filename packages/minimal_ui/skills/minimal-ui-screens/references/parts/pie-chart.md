# Pie or donut chart: `MinimalPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`MinimalBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`MinimalMeter`](meter.md) for one part of a whole.

## How it is made

`MinimalPieChart(…)`

- `required List<MinimalChartSlice> slices`: Names each category and its share of the total.
- `String? centerLabel`: The text under the figure in the hole ("Hours", "Total").
- `String? centerValue`: The figure in the hole; null prints the total.
- `double? size`: Sets the diameter of the chart.
- `double thickness = 22`: Sets the ring thickness.
- `bool legend = true`: Whether it lists the parts beside the ring.
- `bool loading = false`
- `String? emptyLabel`: What a chart with no values says.
- `String? semanticLabel`: Names the budget and plan.
- `String Function(double)? format`: Prints a value in the legend and to a screen reader.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`MinimalChartSlice(label, value, …)`

- `String label`: What it is, in the legend.
- `double value`: How much it is.
- `Color? color`: Its colour; null takes the next of the chart's.

Used with it: [`MinimalButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalPieChart(
            slices: [
              MinimalChartSlice('Supplies', amounts[0]),
              MinimalChartSlice('Travel', amounts[1]),
              MinimalChartSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
