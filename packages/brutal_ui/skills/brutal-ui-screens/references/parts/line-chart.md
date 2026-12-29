# Line chart: `BrutalLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`BrutalBarChart`](bar-chart.md) for a few separate amounts.
- [`BrutalAreaChart`](area-chart.md) for an amount that adds up.
- [`BrutalSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`BrutalLineChart(…)`

- `required List<String> labels`: A label for each position along the horizontal axis.
- `required List<BrutalSeries> series`: The series name and ordered measurements.
- `required String semanticLabel`: Names the chart and period.
- `double height = 220`: Sets the plot height.
- `RawChartValueFormat valueFormat = const RawChartValueFormat()`: How a value is written on the value axis and in what a screen reader hears: in the reader's digits, each tick at its scale's decimals, with a unit (`RawChartValueFormat(suffix: ' h')`).
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the labels are: "Month"); none when null.

## Its pieces

`BrutalSeries(label, values, …)`

- `String label`: Its name, in the legend.
- `List<double> values`: Its values, left to right.
- `Color? color`: Its colour; null takes the next of blue, pink, the lead block's colour, violet and the signal: the look's block colours, each edged in text colour and set on its hard shadow.

Used with it: [`BrutalButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [BrutalSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          BrutalButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
