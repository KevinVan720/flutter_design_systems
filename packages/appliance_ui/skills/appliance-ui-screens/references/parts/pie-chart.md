# Pie or donut chart: `ApplianceDonutChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`ApplianceBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`ApplianceMeter`](meter.md) for one part of a whole.

## How it is made

`ApplianceDonutChart(…)`

- `required List<(String, double)> slices`: The name and the value of each slice.
- `required String semanticLabel`: The name for a screen reader, as what the chart shows.
- `double size = 168`: The width and height.
- `String Function(double)? valueText`: Writes a value, as "£42"; null writes the number in the user's language.
- `bool loading = false`: Whether the values are still loading.
- `String? emptyLabel`: The text of a chart without values; null says "Empty" in the user's language.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, as "Month"; null has none.

Used with it: [`ApplianceButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceDonutChart(
            slices: [
              ('Supplies', amounts[0]),
              ('Travel', amounts[1]),
              ('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
