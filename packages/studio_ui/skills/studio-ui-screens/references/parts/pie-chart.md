# Pie or donut chart: `StudioPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`StudioBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`StudioMeter`](meter.md) for one part of a whole.

## How it is made

`StudioPieChart(…)`

- `required List<StudioSlice> slices`: Names each category and its share of the total.
- `required String semanticLabel`: Names the budget and plan.
- `double size = 200`: Sets the diameter of the chart.
- `String? centerLabel`: What the middle reads; the total when null.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`StudioSlice(label, value, …)`

- `String label`: Its name.
- `double value`: Its amount.
- `Color? color`: Its light; by default by its place.

Used with it: [`StudioButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:studio_ui/studio_ui.dart';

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
          StudioPieChart(
            slices: [
              StudioSlice('Supplies', amounts[0]),
              StudioSlice('Travel', amounts[1]),
              StudioSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          StudioButton(
            Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
