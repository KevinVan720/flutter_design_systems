# Line chart: `HyperLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`HyperBarChart`](bar-chart.md) for a few separate amounts.
- [`HyperAreaChart`](area-chart.md) for an amount that adds up.
- [`HyperSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`HyperLineChart(…)`

- `required List<RawChartSeries> series`: The series, each with its points in the order of x.
- `required String semanticLabel`: The name for a screen reader, which reads a summary of the values after it.
- `List<String>? categories`: The names of the categories.
- `HyperChartXAxis xAxis = HyperChartXAxis.linear`: What is along the x axis if there are no `categories`.
- `String Function(double)? formatX`: Writes an x value; null writes numbers or dates in the app's language.
- `bool yIncludesZero = false`: Whether the scale starts at 0.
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

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              HyperChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    HyperChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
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
