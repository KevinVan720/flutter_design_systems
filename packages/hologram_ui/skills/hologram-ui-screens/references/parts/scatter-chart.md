# Scatter chart: `HologramScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`HologramLineChart`](line-chart.md) for one value over time.
- [`HologramBarChart`](bar-chart.md) for one value of each item.

## How it is made

`HologramScatterChart(…)`

- `required List<HologramScatterSeries> series`: The series, each a `HologramScatterSeries` of x and y points; with more than one, a legend stands under the plot.
- `required String semanticLabel`: What it shows, said first by a screen reader.
- `double height = 200`: Its height, the labels included.
- `HologramChartValueFormat? valueFormat`: How its y values are written, with their unit.
- `String Function(double)? formatX`: How its x values are written; the reader's numbers when null.
- `String? semanticSummary`: The data in a sentence for a screen reader, in place of its own.
- `HologramChartInteraction interaction = HologramChartInteraction.tapAndDrag`: What touches and clicks do.
- `String? emptyLabel`: What the plot says with nothing to show.
- `ValueChanged<HologramChartPoint?>? onActivePointChanged`: Called when the picked point changes.
- `FocusNode? focusNode`: Its focus, to move it from outside.
- `bool autofocus = false`: Whether it takes the focus when it first shows.

## Its pieces

`HologramScatterSeries(label, points, …)`

- `String label`: Its name, in the legend and the readout.
- `List<(double, double)> points`: Its points: an x and a y each.
- `Color? color`: Its light; the theme's series colours in turn when null.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: HologramScatterChart(
      semanticLabel: 'Age and weight',
      valueFormat: const HologramChartValueFormat(suffix: ' kg'),
      formatX: (years) => '${years.round()} years',
      // Age in years across, weight in kilograms up; each series in order
      // of age.
      series: const [
        HologramScatterSeries('Cats', [
          (1.2, 3.6),
          (2.6, 4.4),
          (4.1, 4.9),
          (6.5, 5.2),
          (9, 4.6),
        ]),
        HologramScatterSeries('Dogs', [
          (0.8, 8.5),
          (2, 21),
          (3.5, 18.4),
          (5.2, 27.3),
          (7.8, 24.1),
          (10.5, 19.6),
        ]),
      ],
    ),
  );
}
```
