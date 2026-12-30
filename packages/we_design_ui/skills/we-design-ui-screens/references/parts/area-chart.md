# Area chart: `WeAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`WeLineChart`](line-chart.md) for a value that rises and falls.
- [`WeBarChart`](bar-chart.md) for separate amounts.

## How it is made

`WeAreaChart(…)`

- `required List<RawChartSeries> series`: The series: each a `WeChartSeries` with a label and its points.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `List<String>? categories`: The names along the x axis, one per point.
- `WeChartXAxis xAxis = WeChartXAxis.linear`: What the x values are where there are no `categories`.
- `String Function(double)? formatX`: Writes an x value; null, the reader's numbers or dates.
- `double? height`: The chart's height.
- `WeChartValueFormat? valueFormat`: How a value is written on the axis and in the readout.
- `WeChartPointRef? highlighted`: The point with a mark while none is picked, such as today.
- `String? semanticSummary`: What a screen reader hears of the data; null: a sentence built from it.
- `WeChartInteraction interaction = WeChartInteraction.tapAndDrag`: What touches and clicks do: `WeChartInteraction.tapOnly` leaves drags to a list that scrolls.
- `String? emptyLabel`: What stands in the chart while there is no data.
- `ValueChanged<WeChartPointRef?>? onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the data as a table.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`WeButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          WeAreaChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              WeChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, y) in totals.indexed)
                    WeChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
