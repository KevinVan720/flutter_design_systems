# Scatter chart: `StreamlineScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`StreamlineLineChart`](line-chart.md) for one value over time.
- [`StreamlineBarChart`](bar-chart.md) for one value of each item.

## How it is made

`StreamlineScatterChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader.
- `String Function(double)? formatX`: Writes an x value.
- `String Function(double)? formatY`: Writes a y value.
- `bool yIncludesZero = false`: Whether the y scale starts at zero.
- `double height = 230`: The height of the chart.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `ValueChanged<StreamlineChartPointRef?>? onActivePointChanged`: Called with the picked point, or with null when none is picked any more.
- `String? emptyLabel`: The text in a chart without values; null says "No results" in the user's language.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
    child: StreamlineScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          StreamlineChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets)
                StreamlineChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      formatY: (kg) => '${kg.toStringAsFixed(1)} kg',
    ),
  );
}
```
