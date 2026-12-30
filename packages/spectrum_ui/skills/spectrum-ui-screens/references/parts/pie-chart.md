# Pie or donut chart: `SpectrumDonutChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`SpectrumBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`SpectrumMeter`](meter.md) for one part of a whole.

## How it is made

`SpectrumDonutChart(…)`

- `required List<RawPieSlice> slices`: The parts. Each `SpectrumPieSlice` has a label and a value.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `double size = 180`: The diameter of the ring.
- `Widget? center`: The content in the middle of the ring.
- `bool legend = true`: Whether the names and percentages of the slices are beside the ring, or below it when there is no space.
- `SpectrumChartValueFormat? valueFormat`: How the value of the picked part is written.
- `int? highlighted`: The index of the slice that stands out while none is picked.
- `String? semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `SpectrumChartInteraction interaction = SpectrumChartInteraction.tapAndDrag`: Which gestures pick a slice.
- `ValueChanged<int?>? onActiveSliceChanged`: Called with the picked part.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`SpectrumButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      constraints: const BoxConstraints(maxWidth: 460),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$period · budget by category'),
          const SizedBox(height: 8),
          SpectrumDonutChart(
            size: 168,
            slices: [
              SpectrumPieSlice(label: 'Supplies', value: amounts[0]),
              SpectrumPieSlice(label: 'Travel', value: amounts[1]),
              SpectrumPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          SpectrumButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```
