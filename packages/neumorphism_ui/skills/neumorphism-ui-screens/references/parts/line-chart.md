# Line chart: `NeumorphicLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`NeumorphicBarChart`](bar-chart.md) for a few separate amounts.
- [`NeumorphicAreaChart`](area-chart.md) for an amount that adds up.
- [`NeumorphicSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`NeumorphicLineChart(…)`

- `required String semanticLabel`: Names the chart and period.
- `required List<NeumorphicChartSeries> series`: The series name and ordered measurements.
- `List<String> labels = const []`: A label for each position along the horizontal axis.
- `NeumorphicChartBand? band`: An optional shaded reference interval.
- `String? summary`: An optional spoken summary of the chart.
- `double height = 180`: Sets the plot height.
- `String Function(double)? format`: Formats numeric readings.
- `bool loading = false`: Whether the series are still on their way: the well holds a skeleton of the plot.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`NeumorphicChartBand(low, high, …)`

- `double low`: The lower bound of the shaded interval.
- `double high`: The upper bound of the shaded interval.
- `String? label`: An optional name for the shaded interval.

`NeumorphicChartSeries(label, values)`

- `String label`: The series name used in the legend and semantics.
- `List<double?> values`: Ordered samples; null or non-finite values leave a gap.

Used with it: [`NeumorphicButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [NeumorphicChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
