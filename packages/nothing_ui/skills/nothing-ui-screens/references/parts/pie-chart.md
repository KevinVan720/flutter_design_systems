# Pie or donut chart: `NothingDonutChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`NothingBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`NothingMeter`](meter.md) for one part of a whole.

## How it is made

`NothingDonutChart(…)`

- `required List<RawPieSlice> slices`: The parts. Each `NothingPieSlice` has a label and a value.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `double size = 180`: The diameter of the ring.
- `Widget? center`: The content in the middle of the ring.
- `bool legend = true`: Whether the names of the parts stand beside the ring, or under it on a narrow screen.
- `NothingChartValueFormat? valueFormat`: How the value of the picked part is written.
- `int? highlighted`: The part that stands out while no other is picked.
- `String? semanticSummary`: What a screen reader reads for the whole chart.
- `NothingChartInteraction interaction = NothingChartInteraction.tapAndDrag`: Which presses pick a part. A pointer over a part and the arrow keys always do.
- `ValueChanged<int?>? onActiveSliceChanged`: Called with the picked part.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the data as a table.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`NothingButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          NothingDonutChart(
            size: 168,
            slices: [
              NothingPieSlice(label: 'Supplies', value: amounts[0]),
              NothingPieSlice(label: 'Travel', value: amounts[1]),
              NothingPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          NothingButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```
