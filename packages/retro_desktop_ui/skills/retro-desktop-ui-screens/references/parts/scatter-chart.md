# Scatter chart: `RetroDesktopScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`RetroDesktopLineChart`](line-chart.md) for one value over time.
- [`RetroDesktopBarChart`](bar-chart.md) for one value of each item.

## How it is made

`RetroDesktopScatterChart(…)`

- `required List<RawChartSeries> series`: The series (RawChartSeries), each a list of RawChartPoint(x, y).
- `required String semanticLabel`: What a screen reader calls the chart.
- `double height = 220`: The chart's height.
- `RawChartFormat? formatX`: Writes an x value ("4 y").
- `RawChartFormat? formatY`: Writes a y value; or valueFormat.
- `RawChartValueFormat? valueFormat`: Writes the y values with their unit (" kg").
- `String? semanticSummary`: What a screen reader reads about the points; null takes a sentence made from them.
- `String? emptyLabel`: The text shown without any points; null takes one in the app's language.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: Called when another point is chosen; null when none is.
- `VoidCallback? onShowTable`: Adds "Show data table" for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: What a tap or a drag does; hoverOnly lets a tap reach a card that holds it.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopScatterChart(
      semanticLabel: 'Age and weight',
      series: _pets,
      formatX: (age) => '${age.round()} y',
      valueFormat: const RawChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}
```
