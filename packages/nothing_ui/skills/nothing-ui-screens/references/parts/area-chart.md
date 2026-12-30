# Area chart: `NothingAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`NothingLineChart`](line-chart.md) for a value that rises and falls.
- [`NothingBarChart`](bar-chart.md) for separate amounts.

## How it is made

`NothingAreaChart(…)`

- `required List<RawChartSeries> series`: The data. Each `NothingChartSeries` has a label and its points.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `List<String>? categories`: The labels along the horizontal axis, one for each point.
- `NothingChartXAxis xAxis = NothingChartXAxis.linear`: What the x values are when there are no categories: numbers or dates.
- `String Function(double)? formatX`: How an x value is written under the chart.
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

Used with it: [`NothingButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          NothingAreaChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              NothingChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, y) in totals.indexed)
                    NothingChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          NothingButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
