# Scatter chart: `ExpressiveScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`ExpressiveLineChart`](line-chart.md) for one value over time.
- [`ExpressiveBarChart`](bar-chart.md) for one value of each item.

## How it is made

`ExpressiveScatterChart(…)`

- `required List<RawChartSeries> series`: The series of points.
- `required String semanticLabel`: The name for a screen reader.
- `double height = 220`: The height with the labels, but without the legend that more than one series gets.
- `RawChartFormat? formatX`: Writes an x value; null writes the number in the user's language.
- `RawChartFormat? formatY`: Writes a y value, in place of `valueFormat`.
- `RawChartValueFormat? valueFormat`: Writes a y value with its unit; null writes the number in the user's language.
- `String? semanticSummary`: A sentence about the data, for a screen reader; null makes one from the data.
- `String? emptyLabel`: The text of a chart without points; null says "No results" in the user's language.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called with the point that is picked, or with null when none is.
- `VoidCallback? onShowTable`: Called by a screen reader's "Show data table"; null has no such action.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: Which touches and clicks pick a point.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

// Age in years against weight in kilograms.
const _pets = [
  RawChartSeries(
    label: 'Cats',
    points: [
      RawChartPoint(1, 3.2),
      RawChartPoint(2, 4.1),
      RawChartPoint(4, 4.6),
      RawChartPoint(6, 5.0),
      RawChartPoint(9, 4.4),
      RawChartPoint(12, 3.9),
    ],
  ),
  RawChartSeries(
    label: 'Dogs',
    points: [
      RawChartPoint(1, 9),
      RawChartPoint(3, 22),
      RawChartPoint(5, 28),
      RawChartPoint(7, 25),
      RawChartPoint(10, 30),
      RawChartPoint(13, 18),
    ],
  ),
];

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: ExpressiveScatterChart(
      semanticLabel: 'Age and weight',
      series: _pets,
      formatX: (age) => '${age.round()} y',
      valueFormat: const RawChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}
```
