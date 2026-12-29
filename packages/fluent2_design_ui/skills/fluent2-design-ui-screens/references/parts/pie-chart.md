# Pie or donut chart: `Fluent2PieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`Fluent2BarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`Fluent2Spinner`](meter.md) for one part of a whole.

## How it is made

`Fluent2PieChart(…)`

- `required List<Fluent2PieSlice> slices`: Names each category and its share of the total.
- `String? semanticLabel`: Names the budget and plan.
- `double size = 160`: Sets the diameter of the chart.
- `double thickness = 24`: Sets the ring thickness.
- `Widget? center`: What stands in the hole when nothing is hovered.
- `Color? background`: The colour it stands on; null is the surface.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`Fluent2PieSlice(label, value, …)`

- `String label`: What it is.
- `double value`: Its share, against the others'.
- `String? valueText`: Its value's words; null says the number.
- `Fluent2ChartHue? hue`: Its colour; null takes the next of the fixed order.

Used with it: [`Fluent2Button`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2PieChart(
            slices: [
              Fluent2PieSlice('Supplies', amounts[0]),
              Fluent2PieSlice('Travel', amounts[1]),
              Fluent2PieSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```
