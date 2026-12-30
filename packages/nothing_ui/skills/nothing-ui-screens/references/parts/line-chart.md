# Line chart: `NothingLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`NothingBarChart`](bar-chart.md) for a few separate amounts.
- [`NothingAreaChart`](area-chart.md) for an amount that adds up.
- [`NothingSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`NothingLineChart(…)`

- `required List<RawChartSeries> series`: The series, each with its points in the order of x.
- `required String semanticLabel`: The name for a screen reader, which reads a summary of the values after it.
- `List<String>? categories`: The names of the categories.
- `NothingChartXAxis xAxis = NothingChartXAxis.linear`: What is along the x axis if there are no `categories`.
- `String Function(double)? formatX`: Writes an x value; null writes numbers or dates in the app's language.
- `bool yIncludesZero = false`: Whether the scale starts at 0.
- `double? height`: The height, without the names of the series below; null is 200, or what the rows of a `NothingBarChart` need.
- `NothingChartValueFormat? valueFormat`: How the values are written.
- `NothingChartPointRef? highlighted`: The point that has the accent colour while no other is chosen, such as today.
- `String? semanticSummary`: The summary for a screen reader; null takes one made from the values.
- `NothingChartInteraction interaction = NothingChartInteraction.tapAndDrag`: Which touches and clicks choose a point.
- `String? emptyLabel`: What is shown while there are no values; null is "no results" in the app's language.
- `ValueChanged<NothingChartPointRef?>? onActivePointChanged`: Called with the chosen point, or null when none is chosen any more.
- `VoidCallback? onShowTable`: Shows the values as a table.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`NothingButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});
  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;
  String get period => alternate ? 'February' : 'January';
  List<double> get balances =>
      alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · daily balance'),
          const SizedBox(height: 8),
          NothingLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              NothingChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    NothingChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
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
