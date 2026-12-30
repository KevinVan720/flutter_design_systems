# Scatter chart: `NothingScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`NothingLineChart`](line-chart.md) for one value over time.
- [`NothingBarChart`](bar-chart.md) for one value of each item.

## How it is made

`NothingScatterChart(…)`

- `required List<RawChartSeries> series`: The groups. Each `NothingChartSeries` has a label and points with an x and a y.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `String Function(double)? formatX`: How values are written on the horizontal axis.
- `bool yIncludesZero = false`: Whether the scale starts at 0.
- `double? height`: The height of the chart.
- `NothingChartValueFormat? valueFormat`: How values are written on the axis and next to the picked point.
- `NothingChartPointRef? highlighted`: The point that has the accent while none is picked: the one of today, the one that is still running.
- `String? semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `NothingChartInteraction interaction = NothingChartInteraction.tapAndDrag`: Which touches and clicks pick a point.
- `String? emptyLabel`: What stands in the plot while there are no values; null, the reader's words for "no results".
- `ValueChanged<NothingChartPointRef?>? onActivePointChanged`: Called with the picked point as the pointer or the arrow keys move.
- `VoidCallback? onShowTable`: Shows the data as a table: offered to a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
    child: NothingScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          NothingChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets)
                NothingChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      valueFormat: const NothingChartValueFormat(
        suffix: ' kg',
        fractionDigits: 1,
      ),
    ),
  );
}
```
