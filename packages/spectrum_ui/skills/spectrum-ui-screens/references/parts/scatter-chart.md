# Scatter chart: `SpectrumScatterChart`

A scatter chart sets each item at the place of its two values, one across and one up.

**Use it** to see over many items whether two values go together, such as age and weight.

**Use instead:**

- [`SpectrumLineChart`](line-chart.md) for one value over time.
- [`SpectrumBarChart`](bar-chart.md) for one value of each item.

## How it is made

`SpectrumScatterChart(…)`

- `required List<RawChartSeries> series`: The groups. Each `SpectrumChartSeries` has a label and points with an x and a y.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `String Function(double)? formatX`: How values are written on the horizontal axis.
- `bool yIncludesZero = false`: Whether the values start at 0.
- `double? height`: The height of the chart.
- `SpectrumChartValueFormat? valueFormat`: How values are written on the axis and next to the picked point.
- `SpectrumChartPointRef? highlighted`: A point that stands out while none is picked, such as the one of today.
- `String? semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `SpectrumChartInteraction interaction = SpectrumChartInteraction.tapAndDrag`: Which gestures pick a point.
- `String? emptyLabel`: The text when there are no values; "No results" in the app's language when null.
- `ValueChanged<SpectrumChartPointRef?>? onActivePointChanged`: Called with the picked point as the pointer or the arrow keys move.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Compare pets' age and weight

Cats and dogs by age and weight. Point at the chart to pick the nearest pet; each series has its own mark, so colour is not the only way to tell them apart.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
    child: SpectrumScatterChart(
      semanticLabel: 'Age and weight',
      series: [
        for (final MapEntry(key: kind, value: pets) in _pets.entries)
          SpectrumChartSeries(
            label: kind,
            points: [
              for (final (age, kg) in pets)
                SpectrumChartPoint(age.toDouble(), kg),
            ],
          ),
      ],
      formatX: (age) => '${age.round()} y',
      valueFormat: const SpectrumChartValueFormat(
        suffix: ' kg',
        fractionDigits: 1,
      ),
    ),
  );
}
```
