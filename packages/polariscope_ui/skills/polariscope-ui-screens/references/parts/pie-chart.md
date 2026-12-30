# Pie or donut chart: `PolariscopeDonutChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`PolariscopeBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`PolariscopeMeter`](meter.md) for one part of a whole.

## How it is made

`PolariscopeDonutChart(…)`

- `required List<RawPieSlice> slices`: The slices.
- `required String semanticLabel`: The name for a screen reader.
- `Widget? center`: Shown in the middle while no slice is picked, such as the total.
- `double size = 200`: The diameter.
- `String Function(double)? formatValue`: Writes a value.
- `String? semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `ValueChanged<int?>? onActiveSliceChanged`: Called with the index of the picked slice, or with null when none is picked any more.

Used with it: [`PolariscopeButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeDonutChart(
            size: 168,
            slices: [
              PolariscopePieSlice(label: 'Supplies', value: amounts[0]),
              PolariscopePieSlice(label: 'Travel', value: amounts[1]),
              PolariscopePieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          PolariscopeButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```
