# Scatter chart: `ClayScatter`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`ClayLineChart`](line-chart.md) for one value over time.
- [`ClayBarChart`](bar-chart.md) for one value of each item.

## How it is made

`ClayScatter(…)`

- `required List<RawChartSeries> series`: The data, ClayChartSeries of ClayChartPoint, each series' points in order along x.
- `required String semanticLabel`: Its name, said first: Age and weight.
- `String Function(double)? formatX`: Writes an x value; null writes the number in the user's language.
- `String Function(double)? formatY`: Writes a y value; null writes the number in the user's language.
- `RawChartValueFormat? valueFormat`: How a y value is written beside a picked point and for a screen reader, in place of `formatY`.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `double height = 240`: The plot's height, its axes' words included.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called with the picked point, or null when there is none.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Which touches and clicks pick a point: dragOnly leaves a tap to a card.
- `VoidCallback? onShowTable`: Shows the points as a table ("Show data table").
- `FocusNode? focusNode`
- `bool autofocus = false`

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:clay_ui/clay_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: const ClayScatter(
      semanticLabel: 'Age and weight',
      // Age in years across, weight in kilograms up; each series in order
      // of age.
      series: [
        ClayChartSeries(
          label: 'Cats',
          points: [
            ClayChartPoint(1.2, 3.6),
            ClayChartPoint(2.6, 4.4),
            ClayChartPoint(4.1, 4.9),
            ClayChartPoint(6.5, 5.2),
            ClayChartPoint(9, 4.6),
          ],
        ),
        ClayChartSeries(
          label: 'Dogs',
          points: [
            ClayChartPoint(0.8, 8.5),
            ClayChartPoint(2, 21),
            ClayChartPoint(3.5, 18.4),
            ClayChartPoint(5.2, 27.3),
            ClayChartPoint(7.8, 24.1),
            ClayChartPoint(10.5, 19.6),
          ],
        ),
      ],
    ),
  );
}
```
