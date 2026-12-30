# Scatter chart: `AntScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`AntLineChart`](line-chart.md) for one value over time.
- [`AntBarChart`](bar-chart.md) for one value of each item.

## How it is made

`AntScatterChart(…)`

- `required List<RawChartSeries> series`: The data, each series in order along x.
- `required String semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `String Function(double)? formatX`: Writes an x value; null, the reader's numbers.
- `bool yIncludesZero = false`: Whether the scale of the values begins at 0.
- `double? height`: How high it is, without its legend.
- `AntChartValueFormat? valueFormat`: How values are written, on the axis, over a picked point and for a screen reader.
- `AntChartPointRef? highlighted`: The point that has the accent while none is picked: the one of today, the one that is still running.
- `String? semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `AntChartInteraction interaction = AntChartInteraction.tapAndDrag`: Which touches and clicks pick a point.
- `String? emptyLabel`: What stands in the plot while there are no values; null, the reader's words for "no results".
- `ValueChanged<AntChartPointRef?>? onActivePointChanged`: Called with the picked point, or null when it is let go.
- `VoidCallback? onShowTable`: Shows the data as a table: offered to a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    child: AntScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          AntChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets) AntChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      valueFormat: const AntChartValueFormat(suffix: ' kg', fractionDigits: 1),
    ),
  );
}
```
