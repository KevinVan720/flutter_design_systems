# Area chart: `WeAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`WeLineChart`](line-chart.md) for a value that rises and falls.
- [`WeBarChart`](bar-chart.md) for separate amounts.

## How it is made

`WeAreaChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader.
- `List<String>? categories`: The categories below the chart.
- `WeChartXAxis xAxis = WeChartXAxis.linear`: What the x values are, without `categories`.
- `String Function(double)? formatX`: Writes a value of x; when null, a number or a date in the app's language.
- `double? height`: The height without the legend; when null, 200, or as much as the rows of a horizontal bar chart need.
- `WeChartValueFormat? valueFormat`: How values are written; as plain numbers when null.
- `WeChartPointRef? highlighted`: The point that is highlighted while none is picked, such as the one of today.
- `String? semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `WeChartInteraction interaction = WeChartInteraction.tapAndDrag`: Which gestures pick a point.
- `String? emptyLabel`: The text when there are no values; "No results" in the app's language when null.
- `ValueChanged<WeChartPointRef?>? onActivePointChanged`: Called with the picked point, and with null when none is picked.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.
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
