# Pie or donut chart: `CarbonPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`CarbonBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`CarbonMeter`](meter.md) for one part of a whole.

## How it is made

`CarbonPieChart(…)`

- `required List<RawPieSlice> slices`: The slices.
- `required String semanticLabel`: The chart's name, for a screen reader.
- `String Function(double)? formatValue`: A value as text.
- `Widget? centerLabel`: Text in the middle while nothing is picked (a total; a `Text` takes the figure text style).
- `Widget? centerCaption`: Smaller text under `centerLabel`.
- `double size = 200`: Its side.
- `double holeRadius = 0.55`: The hole's share of the radius; 0 is a full pie.
- `String? semanticSummary`: What it shows, in a sentence, for a screen reader.
- `ValueChanged<int?>? onActiveSliceChanged`: Called as a slice is picked (null when none is).
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

Used with it: [`CarbonButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:carbon_ui/carbon_ui.dart';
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
          CarbonPieChart(
            size: 170,
            slices: [
              RawPieSlice(label: 'Supplies', value: amounts[0]),
              RawPieSlice(label: 'Travel', value: amounts[1]),
              RawPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```
