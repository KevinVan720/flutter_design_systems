# Scatter chart: `PolariscopeScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`PolariscopeLineChart`](line-chart.md) for one value over time.
- [`PolariscopeBarChart`](bar-chart.md) for one value of each item.

## How it is made

`PolariscopeScatterChart(…)`

- `required List<RawChartSeries> series`: The groups: each a `PolariscopeChartSeries` of points at x and y.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `String Function(double)? formatX`: How an x value is written.
- `String Function(double)? formatY`: How a value is written on the axis and in the readout.
- `double height = 240`: The chart's height.
- `String? semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `ValueChanged<PolariscopeChartPointRef?>? onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `String? emptyLabel`: Shown when there are no values; a text in the app's language when null.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
    child: PolariscopeScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          PolariscopeChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets)
                PolariscopeChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      formatY: (kg) => '${kg.toStringAsFixed(1)} kg',
    ),
  );
}
```
