# Line chart: `Fluent2LineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`Fluent2BarChart`](bar-chart.md) for a few separate amounts.
- [`Fluent2AreaChart`](area-chart.md) for an amount that adds up.
- [`Fluent2Sparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`Fluent2LineChart(…)`

- `required List<Fluent2ChartSeries> series`: The series name and ordered measurements.
- `required List<String> labels`: A label for each position along the horizontal axis.
- `String? semanticLabel`: Names the chart and period.
- `double height = 200`: Sets the plot height.
- `String Function(double)? valueLabel`: A value's words; null says the number.
- `Color? background`: The colour it stands on (the marks' ring); null is the surface.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`Fluent2ChartSeries(name, values, …)`

- `String name`: What it is; its legend entry and its card's line.
- `List<double> values`: Its value at each label, the same count as the chart's labels.
- `Fluent2ChartHue? hue`: Its colour; null takes the next of the fixed order, or the brand when it stands alone.

Used with it: [`Fluent2Button`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2LineChart(
            labels: const ['1', '2', '3', '4'],
            series: [Fluent2ChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
