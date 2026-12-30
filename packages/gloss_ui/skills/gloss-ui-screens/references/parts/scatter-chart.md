# Scatter chart: `GlossScatter`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`GlossLineChart`](line-chart.md) for one value over time.
- [`GlossBarChart`](bar-chart.md) for one value of each item.

## How it is made

`GlossScatter(…)`

- `required List<RawChartSeries> series`: The data, ui_core's RawChartSeries of RawChartPoint (gloss_ui exports both), each series' points in order along x.
- `required String semanticLabel`: Its name, said first: Age and weight.
- `String Function(double)? formatX`: How x values are written.
- `String Function(double)? formatY`: How y values are written.
- `RawChartValueFormat? valueFormat`: How a value is written in the readout and for a screen reader, in place of `formatY`.
- `String? semanticSummary`: A summary of the data for a screen reader.
- `double height = 240`: The plot's height, its axes' words included.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called with the picked point, or null.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Which touches and clicks pick a point: dragOnly leaves a tap to a card.
- `VoidCallback? onShowTable`: Shows the points as a table ("Show data table").
- `FocusNode? focusNode`
- `bool autofocus = false`

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: const GlossScatter(
      semanticLabel: 'Age and weight',
      // Age in years across, weight in kilograms up; each series in order
      // of age.
      series: [
        RawChartSeries(
          label: 'Cats',
          points: [
            RawChartPoint(1.2, 3.6),
            RawChartPoint(2.6, 4.4),
            RawChartPoint(4.1, 4.9),
            RawChartPoint(6.5, 5.2),
            RawChartPoint(9, 4.6),
          ],
        ),
        RawChartSeries(
          label: 'Dogs',
          points: [
            RawChartPoint(0.8, 8.5),
            RawChartPoint(2, 21),
            RawChartPoint(3.5, 18.4),
            RawChartPoint(5.2, 27.3),
            RawChartPoint(7.8, 24.1),
            RawChartPoint(10.5, 19.6),
          ],
        ),
      ],
    ),
  );
}
```
