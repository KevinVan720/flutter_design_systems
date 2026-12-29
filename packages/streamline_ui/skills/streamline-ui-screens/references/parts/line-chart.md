# Line chart: `StreamlineLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`StreamlineBarChart`](bar-chart.md) for a few separate amounts.
- [`StreamlineAreaChart`](area-chart.md) for an amount that adds up.
- [`StreamlineSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`StreamlineLineChart(…)`

- `required List<RawChartSeries> series`: The series: each a `StreamlineChartSeries` with a label and its points.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `StreamlineChartXAxis xAxis = RawChartXAxis.linear`: How x runs: linear, by time, or in bands one per category.
- `List<String>? categories`: The names along the x axis, one per point.
- `String Function(double)? formatX`: How an x value is written on the axis and in the readout.
- `String Function(double)? formatY`: How a value is written on the axis and in the readout.
- `bool yIncludesZero = false`: Whether the y axis always reaches zero.
- `double height = 230`: The chart's height.
- `String? semanticSummary`: A sentence a screen reader gives after the label.
- `ValueChanged<StreamlineChartPointRef?>? onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `String? emptyLabel`: What shows when there are no points.

Used with it: [`StreamlineButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          StreamlineLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              StreamlineChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    StreamlineChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          StreamlineButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
