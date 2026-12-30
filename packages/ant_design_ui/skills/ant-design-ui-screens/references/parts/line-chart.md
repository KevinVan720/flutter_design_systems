# Line chart: `AntLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`AntBarChart`](bar-chart.md) for a few separate amounts.
- [`AntAreaChart`](area-chart.md) for an amount that adds up.
- [`AntSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`AntLineChart(…)`

- `required List<RawChartSeries> series`: The data, each series in order along x.
- `required String semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `List<String>? categories`: The names of the x values, where these are categories: a point's x is then its category's place, from 0.
- `AntChartXAxis xAxis = AntChartXAxis.linear`: What the x values are where there are no `categories`.
- `String Function(double)? formatX`: Writes an x value; null, the reader's numbers or dates.
- `bool yIncludesZero = false`: Whether the scale of the values begins at 0.
- `double? height`: How high it is, without its legend.
- `AntChartValueFormat? valueFormat`: How values are written, on the axis, over a picked point and for a screen reader.
- `AntChartPointRef? highlighted`: The point that has the accent while none is picked: the one of today, the one that is still running.
- `String? semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `AntChartInteraction interaction = AntChartInteraction.tapAndDrag`: Which touches and clicks pick a point.
- `String? emptyLabel`: What stands in the plot while there are no values; null, the reader's words for "no results".
- `ValueChanged<AntChartPointRef?>? onActivePointChanged`: Called with the picked point, or null when it is let go.
- `VoidCallback? onShowTable`: Shows the data as a table: offered to a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`AntButton`](icon-button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              AntChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    AntChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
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
