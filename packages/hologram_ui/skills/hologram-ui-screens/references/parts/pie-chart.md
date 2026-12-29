# Pie or donut chart: `HologramDonutChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`HologramBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`HologramMeter`](meter.md) for one part of a whole.

## How it is made

`HologramDonutChart(…)`

- `required List<HologramChartSlice> slices`: The shares, each a `HologramChartSlice`.
- `required String semanticLabel`: What it shows, said first by a screen reader.
- `double size = 168`: The ring's width and height at the reader's usual text size; larger text grows it, as it grows the words in its middle.
- `double thickness = 18`: The ring's thickness.
- `String? centerLabel`: The words under the total in its middle ("Hours").
- `HologramChartValueFormat? valueFormat`: How its values are written, with their unit.
- `String? semanticSummary`: The data in a sentence for a screen reader, in place of its own.
- `HologramChartInteraction interaction = HologramChartInteraction.tapAndDrag`: What touches and clicks do.
- `String? emptyLabel`: What its middle says with nothing to show.
- `bool legend = true`: Whether the shares are listed: beside the ring where the room holds them, under it where it does not.
- `ValueChanged<int?>? onActiveSliceChanged`: Called when the picked share changes.
- `FocusNode? focusNode`: Its focus, to move it from outside.
- `bool autofocus = false`: Whether it takes the focus when it first shows.

## Its pieces

`HologramChartSlice(label, value, …)`

- `String label`: Its name.
- `double value`: Its size; the chart draws it as a share of the total.
- `Color? color`: Its light; the theme's series colours in turn when null.

Used with it: [`HologramButton`](button.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
          HologramDonutChart(
            size: 170,
            centerLabel: 'total',
            valueFormat: const HologramChartValueFormat(prefix: r'$'),
            slices: [
              HologramChartSlice('Supplies', amounts[0]),
              HologramChartSlice('Travel', amounts[1]),
              HologramChartSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```
