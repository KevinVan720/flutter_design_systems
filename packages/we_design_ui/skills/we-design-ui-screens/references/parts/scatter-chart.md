# Scatter chart: `WeScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`WeLineChart`](line-chart.md) for one value over time.
- [`WeBarChart`](bar-chart.md) for one value of each item.

## How it is made

`WeScatterChart(…)`

- `required List<RawChartSeries> series`: The groups: each a `WeChartSeries` of points at x and y.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `String Function(double)? formatX`: Writes an x value; null, the reader's numbers.
- `bool yIncludesZero = false`: Whether the scale of the values begins at 0.
- `double? height`: The chart's height.
- `WeChartValueFormat? valueFormat`: How a value is written on the axis and in the readout.
- `WeChartPointRef? highlighted`: The point with a mark while none is picked.
- `String? semanticSummary`: What a screen reader hears of the data; null: a sentence built from it.
- `WeChartInteraction interaction = WeChartInteraction.tapAndDrag`: What touches and clicks do: `WeChartInteraction.tapOnly` leaves drags to a list that scrolls.
- `String? emptyLabel`: What stands in the chart while there is no data.
- `ValueChanged<WeChartPointRef?>? onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the data as a table.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:we_design_ui/we_design_ui.dart';

// Age in years against weight in kilograms.
const _pets = {
  'Cats': [(1, 3.2), (2, 4.1), (4, 4.6), (6, 5.0), (9, 4.4), (12, 3.9)],
  'Dogs': [(1, 9.0), (3, 22.0), (5, 28.0), (7, 25.0), (10, 30.0), (13, 18.0)],
};

class ComparePets extends StatelessWidget {
  const ComparePets({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480),
    child: WeScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          WeChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets) WeChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      valueFormat: const WeChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}
```
