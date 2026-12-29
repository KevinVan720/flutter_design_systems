# Pie or donut chart: `LacquerPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`LacquerBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`LacquerMeter`](meter.md) for one part of a whole.

## How it is made

`LacquerPieChart(…)`

- `required List<RawPieSlice> slices`: The data.
- `required String semanticLabel`: The chart's name, said first.
- `String Function(double)? formatValue`: The values as text; null: the reader's numbers.
- `String? centerLabel`: A figure in the hole (the total).
- `String? centerCaption`: A word under it.
- `double size = 200`: The donut's width and height.
- `double holeRadius = 0.6`: The hole, as a share of the radius; 0, a pie.
- `String? semanticSummary`: What a screen reader hears of the data; null: a sentence built from it.
- `ValueChanged<int?>? onActiveSliceChanged`: The picked slice changed (null: none).
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

Used with it: [`LacquerButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart';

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
          LacquerPieChart(
            size: 170,
            slices: [
              RawPieSlice(label: 'Supplies', value: amounts[0]),
              RawPieSlice(label: 'Travel', value: amounts[1]),
              RawPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          LacquerButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```
