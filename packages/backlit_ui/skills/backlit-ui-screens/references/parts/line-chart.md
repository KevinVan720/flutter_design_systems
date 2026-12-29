# Line chart: `BacklitLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`BacklitBarChart`](bar-chart.md) for a few separate amounts.
- [`BacklitAreaChart`](area-chart.md) for an amount that adds up.
- [`BacklitSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`BacklitLineChart(…)`

- `required List<RawChartSeries> series`: The series: each a `BacklitChartSeries` with a label and its points.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `List<String>? categories`: The names along the x axis, one per point.
- `BacklitChartXAxis xAxis = BacklitChartXAxis.linear`: What the x values are where there are no `categories`.
- `String Function(double)? formatX`: Writes an x value; null, the reader's numbers or dates.
- `bool yIncludesZero = false`: Whether the scale starts at 0.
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

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              BacklitChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    BacklitChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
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
