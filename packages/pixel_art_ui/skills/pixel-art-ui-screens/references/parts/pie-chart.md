# Pie or donut chart: `PixelDonutChart`

A pie or donut chart shows how a whole is divided.

**Use it** for two to five parts of clearly different size.

**Use instead:**

- [`PixelBarChart`](bar-chart.md) for more parts, or parts of nearly the same size.
- [`PixelMeter`](meter.md) for one part of a whole.

## How it is made

`PixelDonutChart(…)`

- `required List<PixelChartSlice> slices`: The shares: a label and a value each.
- `required String semanticLabel`: What it shows, for a screen reader.
- `int size = 64`: The ring's size, in art pixels.
- `String? centerLabel`: A word under the total in the ring.
- `PixelChartValueFormat? valueFormat`: Writes the values with their unit.
- `String? semanticSummary`: The data in a sentence for a screen reader, in place of its own.
- `PixelChartInteraction interaction = PixelChartInteraction.tapAndDrag`: What touches and clicks do.
- `String? emptyLabel`: What its middle says with nothing to show.
- `bool legend = true`: Whether the shares are named under the ring.
- `FocusNode? focusNode`: Its focus, to move it from outside.
- `bool autofocus = false`: Whether it takes the focus when it first shows.

## Its pieces

`PixelChartSlice(label, value, …)`

- `String label`: Its name.
- `double value`: Its size; the chart draws it as a share of the total.
- `PixelRamp? ramp`: Its colour; the theme's series colours in turn when null.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Compare budget shares

The budget totals 100 in both plans. Switch to Plan B to see ten move from Supplies to Travel while Fees stays at twenty.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          const PixelGapY(6),
          PixelDonutChart(
            size: 84,
            slices: [
              PixelChartSlice('Supplies', amounts[0]),
              PixelChartSlice('Travel', amounts[1]),
              PixelChartSlice('Fees', amounts[2]),
            ],
            semanticLabel: '$period budget by category',
          ),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Plan A' : 'Show Plan B'),
          ),
        ],
      ),
    ),
  );
}
```
