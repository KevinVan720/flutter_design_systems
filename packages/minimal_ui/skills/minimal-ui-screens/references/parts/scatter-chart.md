# Scatter chart: `MinimalScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`MinimalLineChart`](line-chart.md) for one value over time.
- [`MinimalBarChart`](bar-chart.md) for one value of each item.

## How it is made

`MinimalScatterChart(…)`

- `required List<RawChartSeries> series`: The series (RawChartSeries), each a list of RawChartPoint(x, y).
- `required String semanticLabel`: What a screen reader calls the chart.
- `double height = 220`: The chart's height.
- `RawChartFormat? formatX`: Writes an x value ("4 y").
- `RawChartFormat? formatY`: Writes a y value; or valueFormat.
- `RawChartValueFormat? valueFormat`: Writes the y values with their unit (" kg").
- `String? semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `String? emptyLabel`: Shown when there are no points; "No data" when null.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called with the point that is picked, or with null when none is.
- `VoidCallback? onShowTable`: Adds "Show data table" for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: What a tap or a drag does; hoverOnly lets a tap reach a card that holds it.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
    child: MinimalScatterChart(
      semanticLabel: 'Age and weight',
      series: _pets,
      formatX: (age) => '${age.round()} y',
      valueFormat: const RawChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}
```
