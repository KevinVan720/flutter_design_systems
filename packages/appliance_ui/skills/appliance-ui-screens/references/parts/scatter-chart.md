# Scatter chart: `ApplianceScatter`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`ApplianceLineChart`](line-chart.md) for one value over time.
- [`ApplianceBarChart`](bar-chart.md) for one value of each item.

## How it is made

`ApplianceScatter(…)`

- `required List<RawChartSeries> series`: The data, ApplianceChartSeries of ApplianceChartPoint, each series' points in order along x.
- `required String semanticLabel`: Its name, said first: Age and weight.
- `String Function(double)? formatX`: Writes an x value; null writes the number in the user's language.
- `String Function(double)? formatY`: Writes a y value; null writes the number in the user's language.
- `RawChartValueFormat? valueFormat`: How a y value is written beside a picked point and for a screen reader, in place of `formatY`.
- `String? semanticSummary`: A sentence about the values for a screen reader; null reads a summary.
- `double height = 240`: The plot's height, its axes' words included.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called with the picked point, or null when there is none.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Which touches and clicks pick a point: dragOnly leaves a tap to a card.
- `VoidCallback? onShowTable`: Shows the points as a table ("Show data table").
- `FocusNode? focusNode`
- `bool autofocus = false`

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: const ApplianceScatter(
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
