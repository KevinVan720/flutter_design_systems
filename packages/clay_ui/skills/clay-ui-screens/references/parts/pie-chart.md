# Pie or donut chart: `ClayPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`ClayBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`ClayMeter`](meter.md) for one part of a whole.

## How it is made

`ClayPieChart(…)`

- `required List<RawPieSlice> slices`: The slices, clockwise from twelve o'clock.
- `required String semanticLabel`: The chart's name, said first.
- `String Function(double)? formatValue`: Writes a value; null writes the number in the user's language.
- `String? centerLabel`: The text in the hole while no slice is picked, such as the total; null shows none.
- `String? centerCaption`: A smaller text under `centerLabel`.
- `double size = 200`: The donut's side.
- `double holeRadius = 0.58`: The size of the hole, from 0 for none to 1.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `ValueChanged<int?>? onActiveSliceChanged`: Called with the index of the slice that is picked, or with null when none is.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the first column of the table, such as "Month"; null shows none.

Used with it: [`ClayButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayPieChart(
            size: 110,
            slices: [
              ClayPieSlice(label: 'Supplies', value: amounts[0]),
              ClayPieSlice(label: 'Travel', value: amounts[1]),
              ClayPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          ClayButton(
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
