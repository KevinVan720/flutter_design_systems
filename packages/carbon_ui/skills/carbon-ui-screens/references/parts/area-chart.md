# Area chart: `CarbonAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`CarbonLineChart`](line-chart.md) for a value that rises and falls.
- [`CarbonBarChart`](bar-chart.md) for separate amounts.

## How it is made

`CarbonAreaChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required String semanticLabel`: The chart's name, for a screen reader.
- `CarbonChartXAxis xAxis = RawChartXAxis.linear`: How x reads.
- `List<String>? categories`: The categories' names, with `RawChartXAxis.band`.
- `String Function(double)? formatX`: An x value as text.
- `String Function(double)? formatY`: A y value as text.
- `double height = 220`: Its height.
- `String? semanticSummary`: What it shows, in a sentence, for a screen reader.
- `ValueChanged<CarbonChartPointRef?>? onActivePointChanged`: Called as a point is picked (null when none is).
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

Used with it: [`CarbonButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonAreaChart(
            height: 160,
            // The days, 1 to 4 (the x values count from 0).
            formatX: (x) => x == x.roundToDouble() ? '${x.toInt() + 1}' : '',
            series: [
              RawChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, y) in totals.indexed)
                    RawChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
