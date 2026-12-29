# Area chart: `StreamlineAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`StreamlineLineChart`](line-chart.md) for a value that rises and falls.
- [`StreamlineBarChart`](bar-chart.md) for separate amounts.

## How it is made

`StreamlineAreaChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required String semanticLabel`: What a screen reader calls the chart.
- `StreamlineChartXAxis xAxis = RawChartXAxis.linear`: What the x values are.
- `List<String>? categories`: Names for whole x values (days, months).
- `String Function(double)? formatX`: Writes an x value.
- `String Function(double)? formatY`: Writes a y value.
- `double height = 230`: The card's height.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; one from the data when null.
- `ValueChanged<StreamlineChartPointRef?>? onActivePointChanged`: Called with the picked point, or null.
- `String? emptyLabel`: The words on an empty card; the reader's words for "No results" when null.

Used with it: [`StreamlineButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          const SizedBox(height: 8),
          StreamlineAreaChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              StreamlineChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, y) in totals.indexed)
                    StreamlineChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          StreamlineButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
