# Pie or donut chart: `StreamlineDonutChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`StreamlineBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`StreamlineMeter`](meter.md) for one part of a whole.

## How it is made

`StreamlineDonutChart(…)`

- `required List<RawPieSlice> slices`: The slices, the first from twelve o'clock.
- `required String semanticLabel`: The name for a screen reader.
- `Widget? center`: What stands in the middle while no slice is picked, as a total.
- `double size = 200`: The width and height of the chart.
- `String Function(double)? formatValue`: Writes a value.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `ValueChanged<int?>? onActiveSliceChanged`: Called with the index of the picked slice, or with null when none is picked any more.

Used with it: [`StreamlineButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          const SizedBox(height: 8),
          StreamlineDonutChart(
            size: 168,
            slices: [
              StreamlinePieSlice(label: 'Supplies', value: amounts[0]),
              StreamlinePieSlice(label: 'Travel', value: amounts[1]),
              StreamlinePieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          StreamlineButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```
