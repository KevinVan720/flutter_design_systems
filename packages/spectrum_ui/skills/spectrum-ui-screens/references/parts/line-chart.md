# Line chart: `SpectrumLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`SpectrumBarChart`](bar-chart.md) for a few separate amounts.
- [`SpectrumAreaChart`](area-chart.md) for an amount that adds up.
- [`SpectrumSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`SpectrumLineChart(…)`

- `required List<RawChartSeries> series`: The data. Each `SpectrumChartSeries` has a label and its points.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `List<String>? categories`: The labels along the horizontal axis, one for each point.
- `SpectrumChartXAxis xAxis = SpectrumChartXAxis.linear`: What the x values are where there are no `categories`.
- `String Function(double)? formatX`: Writes an x value; null, the reader's numbers or dates.
- `bool yIncludesZero = false`: Whether the scale of the values begins at 0.
- `double? height`: The height of the chart.
- `SpectrumChartValueFormat? valueFormat`: How values are written on the axis and next to the picked point.
- `SpectrumChartPointRef? highlighted`: The point that has the accent while none is picked: the one of today, the one that is still running.
- `String? semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `SpectrumChartInteraction interaction = SpectrumChartInteraction.tapAndDrag`: Which touches and clicks pick a point.
- `String? emptyLabel`: What stands in the plot while there are no values; null, the reader's words for "no results".
- `ValueChanged<SpectrumChartPointRef?>? onActivePointChanged`: Called with the picked point as the pointer or the arrow keys move.
- `VoidCallback? onShowTable`: Shows the data as a table: offered to a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`SpectrumButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          SpectrumLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              SpectrumChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    SpectrumChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          SpectrumButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
