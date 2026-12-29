# Area chart: `BacklitAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`BacklitLineChart`](line-chart.md) for a value that rises and falls.
- [`BacklitBarChart`](bar-chart.md) for separate amounts.

## How it is made

`BacklitAreaChart(…)`

- `required List<RawChartSeries> series`: The series: each a `BacklitChartSeries` with a label and its points.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `List<String>? categories`: The names along the x axis, one per point.
- `BacklitChartXAxis xAxis = BacklitChartXAxis.linear`: What the x values are where there are no `categories`.
- `String Function(double)? formatX`: Writes an x value; null, the reader's numbers or dates.
- `double? height`: The chart's height.
- `BacklitChartValueFormat? valueFormat`: How a value is written on the axis and in the readout.
- `BacklitChartPointRef? highlighted`: The point that glows while none is picked, such as today.
- `String? semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `BacklitChartInteraction interaction = BacklitChartInteraction.tapAndDrag`: Which touches and clicks pick a point.
- `String? emptyLabel`: What stands in the chart while there is no data.
- `ValueChanged<BacklitChartPointRef?>? onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `VoidCallback? onShowTable`: Shows the data as a table: offered to a screen reader.
- `FocusNode? focusNode`: Its focus; null, its own.
- `bool autofocus = false`: Whether it takes the focus when it first shows.

Used with it: [`BacklitButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitAreaChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              BacklitChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, y) in totals.indexed)
                    BacklitChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          BacklitButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
