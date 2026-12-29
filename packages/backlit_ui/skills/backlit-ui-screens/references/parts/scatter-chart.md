# Scatter chart: `BacklitScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`BacklitLineChart`](line-chart.md) for one value over time.
- [`BacklitBarChart`](bar-chart.md) for one value of each item.

## How it is made

`BacklitScatterChart(…)`

- `required List<RawChartSeries> series`: The groups: each a `BacklitChartSeries` of points at x and y.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `String Function(double)? formatX`: How an x value is written.
- `bool yIncludesZero = false`: Whether the scale of the values begins at 0.
- `double? height`: The chart's height.
- `BacklitChartValueFormat? valueFormat`: How a value is written on the axis and in the readout.
- `BacklitChartPointRef? highlighted`: The point that glows while none is picked.
- `String? semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `BacklitChartInteraction interaction = BacklitChartInteraction.tapAndDrag`: Which touches and clicks pick a point.
- `String? emptyLabel`: What stands in the chart while there is no data.
- `ValueChanged<BacklitChartPointRef?>? onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `VoidCallback? onShowTable`: Shows the data as a table: offered to a screen reader.
- `FocusNode? focusNode`: Its focus; null, its own.
- `bool autofocus = false`: Whether it takes the focus when it first shows.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
    child: BacklitScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          BacklitChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets)
                BacklitChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      valueFormat: const BacklitChartValueFormat(
        suffix: ' kg',
        fractionDigits: 1,
      ),
    ),
  );
}
```
