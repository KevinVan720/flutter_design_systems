# Pie or donut chart: `AntPieChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`AntBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`AntMeter`](meter.md) for one part of a whole.

## How it is made

`AntPieChart(…)`

- `required List<RawPieSlice> slices`: The parts, the greatest first where their order is free.
- `required String semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `double size = 180`: How wide it is.
- `double innerRadius = 0`: How much of the radius stays open in the middle, from 0 to 1.
- `Widget? center`: What stands in the open middle: a total.
- `bool legend = true`: Whether the names of the slices stand over it.
- `AntChartValueFormat? valueFormat`: How the amounts are written.
- `int? highlighted`: The index of the slice that stands out while none is picked.
- `String? semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `AntChartInteraction interaction = AntChartInteraction.tapAndDrag`: Which gestures pick a slice.
- `ValueChanged<int?>? onActiveSliceChanged`: Called with the picked slice's place, or null when it is let go.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`AntButton`](icon-button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntPieChart(
            size: 168,
            slices: [
              AntPieSlice(label: 'Supplies', value: amounts[0]),
              AntPieSlice(label: 'Travel', value: amounts[1]),
              AntPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```
