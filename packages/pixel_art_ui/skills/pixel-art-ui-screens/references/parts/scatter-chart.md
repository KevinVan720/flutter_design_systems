# Scatter chart: `PixelScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`PixelLineChart`](line-chart.md) for one value over time.
- [`PixelBarChart`](bar-chart.md) for one value of each item.

## How it is made

`PixelScatterChart(…)`

- `required List<PixelScatterSeries> series`: The series (PixelScatterSeries), each a name and a list of (x, y) points.
- `required String semanticLabel`: What a screen reader calls the chart.
- `int height = 80`: The chart's height, in art pixels.
- `PixelChartValueFormat? valueFormat`: Writes the y values with their unit (" kg").
- `String Function(double)? formatX`: How its x values are written, along the foot and for the picked point.
- `String? semanticSummary`: The data in a sentence for a screen reader, in place of its own.
- `PixelChartInteraction interaction = PixelChartInteraction.tapAndDrag`: What a tap or a drag does; tapOnly leaves drags to a list that scrolls.
- `String? emptyLabel`: What the plot says with nothing to show.
- `ValueChanged<PixelChartPoint?>? onActivePointChanged`: Called with the point picked, or null.
- `FocusNode? focusNode`: Its focus, to move it from outside.
- `bool autofocus = false`: Whether it takes the focus when it first shows.

## Its pieces

`PixelScatterSeries(label, points, …)`

- `String label`: Its name, in the legend and the readout.
- `List<(double, double)> points`: Its points: an x and a y each.
- `PixelRamp? ramp`: Its colour; the theme's series colours in turn when null.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

// Age in years against weight in kilograms.
const _pets = [
  PixelScatterSeries('Cats', [
    (1, 3.2),
    (2, 4.1),
    (4, 4.6),
    (6, 5.0),
    (9, 4.4),
    (12, 3.9),
  ]),
  PixelScatterSeries('Dogs', [
    (1, 9),
    (3, 22),
    (5, 28),
    (7, 25),
    (10, 30),
    (13, 18),
  ]),
];

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: const PixelScatterChart(
      semanticLabel: 'Age and weight',
      series: _pets,
      valueFormat: PixelChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}
```
