# Area chart: `LacquerAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`LacquerLineChart`](line-chart.md) for a value that rises and falls.
- [`LacquerBarChart`](bar-chart.md) for separate amounts.

## How it is made

`LacquerAreaChart(…)`

- `required List<RawChartSeries> series`: Series to plot.
- `required String semanticLabel`: Screen-reader summary label.
- `LacquerChartXAxis xAxis = RawChartXAxis.linear`: The labels along the horizontal axis.
- `List<String>? categories`: Optional category labels along the x-axis.
- `String Function(double)? formatX`: Writes a point’s horizontal value for its readout.
- `String Function(double)? formatY`: Writes a point’s value for its readout and the axis.
- `double height = 220`: Chart canvas height in logical pixels.
- `String? semanticSummary`: What a screen reader hears of the whole chart; null, a summary from the data.
- `ValueChanged<LacquerChartPointRef?>? onActivePointChanged`: Called with the point a pointer, a finger or the arrow keys pick; null when none.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

Used with it: [`LacquerButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
          LacquerAreaChart(
            height: 160,
            categories: const ['1', '2', '3', '4'],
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
          LacquerButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
