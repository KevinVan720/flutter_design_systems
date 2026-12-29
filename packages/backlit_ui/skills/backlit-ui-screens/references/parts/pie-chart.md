# Pie or donut chart: `BacklitDonutChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`BacklitBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`BacklitMeter`](meter.md) for one part of a whole.

## How it is made

`BacklitDonutChart(…)`

- `required List<RawPieSlice> slices`: The parts: each a `BacklitPieSlice` with a label and a value.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `double size = 180`: The ring's diameter.
- `Widget? center`: What stands in the hole.
- `bool legend = true`: Whether the names stand beside the ring, or under it where there is no room.
- `BacklitChartValueFormat? valueFormat`: How a value is written in the readout.
- `int? highlighted`: The part that stands out while none is picked.
- `String? semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `BacklitChartInteraction interaction = BacklitChartInteraction.tapAndDrag`: Which touches and clicks pick a slice.
- `ValueChanged<int?>? onActiveSliceChanged`: Receives the picked slice.
- `VoidCallback? onShowTable`: Shows the data as a table: offered to a screen reader.
- `FocusNode? focusNode`: Its focus; null, its own.
- `bool autofocus = false`: Whether it takes the focus when it first shows.

Used with it: [`BacklitButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitDonutChart(
            size: 168,
            slices: [
              BacklitPieSlice(label: 'Supplies', value: amounts[0]),
              BacklitPieSlice(label: 'Travel', value: amounts[1]),
              BacklitPieSlice(label: 'Fees', value: amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          BacklitButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```
