# Line chart: `MinimalLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`MinimalBarChart`](bar-chart.md) for a few separate amounts.
- [`MinimalAreaChart`](area-chart.md) for an amount that adds up.
- [`MinimalSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`MinimalLineChart(…)`

- `required List<MinimalChartSeries> series`: The series name and ordered measurements.
- `List<String>? labels`: A label for each position along the horizontal axis.
- `double? height`: Sets the plot height.
- `bool loading = false`: Whether the data is still coming: a skeleton.
- `String? emptyLabel`: What a chart with no values says.
- `String? semanticLabel`: Names the chart and period.
- `String Function(double)? format`: Formats numeric readings.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`MinimalChartSeries(name, values, …)`

- `String name`: What it measures, in the legend.
- `List<double> values`: Its values, one per label.
- `Color? color`: Its colour; null takes the next of the chart's.

Used with it: [`MinimalButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [MinimalChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
