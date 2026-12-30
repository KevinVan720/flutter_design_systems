# Scatter chart: `NothingScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`NothingLineChart`](line-chart.md) for one value over time.
- [`NothingBarChart`](bar-chart.md) for one value of each item.

## How it is made

`NothingScatterChart(…)`

- `required List<RawChartSeries> series`: The series, each with its points in the order of x.
- `required String semanticLabel`: The name for a screen reader, which reads a summary of the values after it.
- `String Function(double)? formatX`: Writes an x value; null writes numbers in the app's language.
- `bool yIncludesZero = false`: Whether the scale of the values starts at 0.
- `double? height`: The height, without the names of the series below; null is 200, or what the rows of a `NothingBarChart` need.
- `NothingChartValueFormat? valueFormat`: How the values are written.
- `NothingChartPointRef? highlighted`: The point that has the accent colour while no other is chosen, such as today.
- `String? semanticSummary`: The summary for a screen reader; null takes one made from the values.
- `NothingChartInteraction interaction = NothingChartInteraction.tapAndDrag`: Which touches and clicks choose a point.
- `String? emptyLabel`: What is shown while there are no values; null is "no results" in the app's language.
- `ValueChanged<NothingChartPointRef?>? onActivePointChanged`: Called with the chosen point, or null when none is chosen any more.
- `VoidCallback? onShowTable`: Shows the values as a table.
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
