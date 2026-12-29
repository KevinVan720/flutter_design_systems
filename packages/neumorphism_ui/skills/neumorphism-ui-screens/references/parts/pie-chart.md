# Pie or donut chart: `NeumorphicPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`NeumorphicBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`NeumorphicMeter`](meter.md) for one part of a whole.

## How it is made

`NeumorphicPieChart(…)`

- `required String semanticLabel`: Names the budget and plan.
- `required List<NeumorphicPieSlice> slices`: Names each category and its share of the total.
- `String? total`: The figure in the middle; null prints the formatted sum.
- `String? caption`: The text under the middle figure.
- `String? summary`: An optional spoken summary; null reads every slice and its share.
- `double size = 168`: Sets the diameter of the chart.
- `String Function(double)? format`: Formats amounts for the middle and the key.
- `bool loading = false`: Whether the parts are still on their way.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`NeumorphicPieSlice(label, value)`

- `String label`: The part's name, in the key and the readout.
- `double value`: The part's amount; the ring shows its share of the sum.

Used with it: [`NeumorphicButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicPieChart(
            slices: [
              NeumorphicPieSlice('Supplies', amounts[0]),
              NeumorphicPieSlice('Travel', amounts[1]),
              NeumorphicPieSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
