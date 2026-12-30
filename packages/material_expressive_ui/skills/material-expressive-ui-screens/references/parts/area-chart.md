# Area chart: `ExpressiveAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`ExpressiveLineChart`](line-chart.md) for a value that rises and falls.
- [`ExpressiveBarChart`](bar-chart.md) for separate amounts.

## How it is made

`ExpressiveAreaChart(…)`

- `required List<ExpressiveChartPoint> points`: Labelled values in display order.
- `int? highlight`: The index of the point that stands out; null for none.
- `double aspectRatio = 2`: Controls the width relative to the plot height.
- `String? semanticLabel`: Overrides the spoken description that the chart builds from its labelled values.
- `ExpressiveChartTarget? target`: A goal; null for none.
- `bool loading = false`: Whether the values are still loading.
- `bool tooltip = false`: Whether the value under the pointer is shown above it.
- `RawChartInteraction? interaction`: What a tap and a drag on the chart do; when null, this depends on what is around it.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month"; null for none.

## Its pieces

`ExpressiveChartPoint(label, value, …)`

- `String label`: The label below the chart.
- `double value`: The value.
- `double? at`: Where it is along the chart, such as the hour of a day; when null, its index.
- `Color? color`: Its colour in a line chart, such as for a value that is too high; the line's when null.

`ExpressiveChartTarget(value, …)`

- `double value`: The value.
- `required String label`: The name for a screen reader.

Used with it: [`ExpressiveFilledButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});
  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get totals =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · cumulative spending'),
          const SizedBox(height: 12),
          ExpressiveAreaChart(
            points: [
              for (var i = 0; i < totals.length; i++)
                ExpressiveChartPoint('Day ${i + 1}', totals[i]),
            ],
          ),
          const SizedBox(height: 12),
          ExpressiveFilledButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
