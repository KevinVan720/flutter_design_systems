# Line chart: `LacquerLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`LacquerBarChart`](bar-chart.md) for a few separate amounts.
- [`LacquerAreaChart`](area-chart.md) for an amount that adds up.
- [`LacquerSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`LacquerLineChart(…)`

- `required List<RawChartSeries> series`: The data.
- `required String semanticLabel`: The chart's name, said first.
- `LacquerChartXAxis xAxis = RawChartXAxis.linear`: What the x values are.
- `List<String>? categories`: A band axis's category names.
- `String Function(double)? formatX`: The x values as text; null: the reader's numbers or dates.
- `String Function(double)? formatY`: The y values as text; null: the reader's numbers.
- `bool yIncludesZero = false`: Whether the y scale reaches 0.
- `double height = 220`: The chart's height.
- `String? semanticSummary`: What a screen reader hears of the data; null: a sentence built from it.
- `ValueChanged<LacquerChartPointRef?>? onActivePointChanged`: The picked point changed (null: none).
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

Used with it: [`LacquerButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
          const SizedBox(height: 12),
          LacquerLineChart(
            height: 160,
            categories: const ['1', '2', '3', '4'],
            series: [
              RawChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    RawChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          LacquerButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
