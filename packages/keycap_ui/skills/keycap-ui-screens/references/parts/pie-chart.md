# Pie or donut chart: `KeycapDonutChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`KeycapBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`KeycapMeter`](meter.md) for one part of a whole.

## How it is made

`KeycapDonutChart(…)`

- `required List<(String, double)> slices`: The shares: a label and a value each.
- `required String semanticLabel`: What it shows, for a screen reader.
- `double size = 200`: The chart's size.
- `String? centerLabel`: The text under the total in its middle ("Notes", "Total").
- `String Function(double)? valueText`: How a value reads, with its unit ("4 h", "€12"); plain figures in the reader's digits when null.
- `bool loading = false`: Whether its values are on their way.
- `Widget? empty`: What the well says with nothing to show.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

Used with it: [`KeycapButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapDonutChart(
            size: 170,
            slices: [
              ('Supplies', amounts[0]),
              ('Travel', amounts[1]),
              ('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```
