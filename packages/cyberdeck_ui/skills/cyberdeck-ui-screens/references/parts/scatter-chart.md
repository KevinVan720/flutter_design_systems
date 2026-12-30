# Scatter chart: `CyberdeckScatter`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`CyberdeckLineChart`](line-chart.md) for one value over time.
- [`CyberdeckBarChart`](bar-chart.md) for one value of each item.

## How it is made

`CyberdeckScatter(…)`

- `required List<RawChartSeries> series`: The data, ui_core's RawChartSeries of RawChartPoint (cyberdeck_ui exports both, as its line and bar charts take), each series' points in order along x.
- `required String semanticLabel`: Its name, said first: Age and weight.
- `String Function(double)? formatX`: Writes an x value.
- `String Function(double)? formatY`: Writes a y value.
- `RawChartValueFormat? valueFormat`: Writes a value for a screen reader and for the chosen point, in place of `formatY`.
- `String? semanticSummary`: The summary for a screen reader; null takes one made from the values.
- `double height = 240`: The plot's height, its axes' words included.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called with the chosen point, or with null for none.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Which touches and clicks pick a point: dragOnly leaves a tap to a card.
- `VoidCallback? onShowTable`: Shows the points as a table ("Show data table").
- `FocusNode? focusNode`
- `bool autofocus = false`

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: const CyberdeckScatter(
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
