# Area chart: `HyperAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`HyperLineChart`](line-chart.md) for a value that rises and falls.
- [`HyperBarChart`](bar-chart.md) for separate amounts.

## How it is made

`HyperAreaChart(…)`

- `required List<RawChartSeries> series`: The series, each with its points in the order of x.
- `required String semanticLabel`: The name for a screen reader, which reads a summary of the values after it.
- `List<String>? categories`: The names of the categories.
- `HyperChartXAxis xAxis = HyperChartXAxis.linear`: What is along the x axis if there are no `categories`.
- `String Function(double)? formatX`: Writes an x value; null writes numbers or dates in the app's language.
- `double? height`: The height, without the names of the series below; null is 200, or what the rows of a `HyperBarChart` need.
- `HyperChartValueFormat? valueFormat`: How the values are written.
- `HyperChartPointRef? highlighted`: The point that has the accent colour while no other is chosen, such as today.
- `String? semanticSummary`: The summary for a screen reader; null takes one made from the values.
- `HyperChartInteraction interaction = HyperChartInteraction.tapAndDrag`: Which touches and clicks choose a point.
- `String? emptyLabel`: What is shown while there are no values; null is "no results" in the app's language.
- `ValueChanged<HyperChartPointRef?>? onActivePointChanged`: Called with the chosen point, or null when none is chosen any more.
- `VoidCallback? onShowTable`: Shows the values as a table.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`HyperButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperAreaChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              HyperChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, y) in totals.indexed)
                    HyperChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          HyperButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
