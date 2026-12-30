# Pie or donut chart: `WeDonutChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`WeBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`WeMeter`](meter.md) for one part of a whole.

## How it is made

`WeDonutChart(…)`

- `required List<RawPieSlice> slices`: The parts, the greatest first where their order is free.
- `required String semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `double size = 180`: How wide the ring is.
- `Widget? center`: What stands in the middle while no slice is picked: a total.
- `bool legend = true`: Whether the names of the slices stand beside the ring, or under it where there is no room.
- `WeChartValueFormat? valueFormat`: How the amounts are written.
- `int? highlighted`: The slice that stands out while none is picked.
- `String? semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `WeChartInteraction interaction = WeChartInteraction.tapAndDrag`: Which touches and clicks pick a slice. A pointer over it and the arrow keys always do.
- `ValueChanged<int?>? onActiveSliceChanged`: Called with the picked slice's place, or null when it is let go.
- `VoidCallback? onShowTable`: Shows the data as a table: offered to a screen reader. Null, not offered.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`WeButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          WeDonutChart(
            size: 168,
            slices: [
              WePieSlice(label: 'Supplies', value: amounts[0]),
              WePieSlice(label: 'Travel', value: amounts[1]),
              WePieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```
