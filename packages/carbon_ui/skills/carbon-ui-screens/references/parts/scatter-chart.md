# Scatter chart: `CarbonScatter`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`CarbonLineChart`](line-chart.md) for one value over time.
- [`CarbonBarChart`](bar-chart.md) for one value of each item.

## How it is made

`CarbonScatter(…)`

- `required List<RawChartSeries> series`: The data, CarbonChartSeries of CarbonChartPoint, each series' points in order along x.
- `required String semanticLabel`: Its name, said first: Age and weight.
- `String Function(double)? formatX`: The text of an x value; null writes the plain number.
- `String Function(double)? formatY`: The text of a y value; null writes the plain number.
- `RawChartValueFormat? valueFormat`: How a y value is written, such as with a unit, in place of `formatY`.
- `String? semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `double height = 240`: The plot's height, its axes' words included.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called with the point that is picked, or with null when none is.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Which touches and clicks pick a point: dragOnly leaves a tap to a card.
- `VoidCallback? onShowTable`: Shows the points as a table ("Show data table").
- `FocusNode? focusNode`
- `bool autofocus = false`

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: const CarbonScatter(
      semanticLabel: 'Age and weight',
      // Age in years across, weight in kilograms up; each series in order
      // of age.
      series: [
        CarbonChartSeries(
          label: 'Cats',
          points: [
            CarbonChartPoint(1.2, 3.6),
            CarbonChartPoint(2.6, 4.4),
            CarbonChartPoint(4.1, 4.9),
            CarbonChartPoint(6.5, 5.2),
            CarbonChartPoint(9, 4.6),
          ],
        ),
        CarbonChartSeries(
          label: 'Dogs',
          points: [
            CarbonChartPoint(0.8, 8.5),
            CarbonChartPoint(2, 21),
            CarbonChartPoint(3.5, 18.4),
            CarbonChartPoint(5.2, 27.3),
            CarbonChartPoint(7.8, 24.1),
            CarbonChartPoint(10.5, 19.6),
          ],
        ),
      ],
    ),
  );
}
```
