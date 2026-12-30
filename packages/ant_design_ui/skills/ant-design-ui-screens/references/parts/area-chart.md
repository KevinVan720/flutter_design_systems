# Area chart: `AntAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`AntLineChart`](line-chart.md) for a value that rises and falls.
- [`AntBarChart`](bar-chart.md) for separate amounts.

## How it is made

`AntAreaChart(…)`

- `required List<RawChartSeries> series`: The data, each series in order along x.
- `required String semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `List<String>? categories`: The names of the x values, where these are categories: a point's x is then its category's place, from 0.
- `AntChartXAxis xAxis = AntChartXAxis.linear`: What the x values are, without `categories`.
- `String Function(double)? formatX`: Writes a value of x; when null, a number or a date in the app's language.
- `double? height`: How high it is, without its legend.
- `AntChartValueFormat? valueFormat`: How values are written, on the axis, over a picked point and for a screen reader.
- `AntChartPointRef? highlighted`: A point that stands out while none is picked, such as the one of today.
- `String? semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `AntChartInteraction interaction = AntChartInteraction.tapAndDrag`: Which gestures pick a point.
- `String? emptyLabel`: The text when there are no values; "No results" in the app's language when null.
- `ValueChanged<AntChartPointRef?>? onActivePointChanged`: Called with the picked point, or null when it is let go.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`AntButton`](icon-button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntAreaChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              AntChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, y) in totals.indexed)
                    AntChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
