# Line chart: `GlossLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`GlossBarChart`](bar-chart.md) for a few separate amounts.
- [`GlossAreaChart`](area-chart.md) for an amount that adds up.
- [`GlossSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`GlossLineChart(…)`

- `required List<String> labels`: A label for each position along the horizontal axis.
- `required List<GlossSeries> series`: The series name and ordered measurements.
- `required String semanticLabel`: Names the chart and period.
- `double height = 200`: Sets the plot height.
- `RawChartValueFormat? valueFormat`: How values are written on the axis and for a screen reader, with a unit if you like (`RawChartValueFormat(suffix: ' h')`).
- `bool showTableToggle = false`: Whether a "Show data table" button stands under the chart.
- `String? labelHeader`: The heading of the table's first column, such as "Month".

## Its pieces

`GlossSeries(label, values, …)`

- `String label`: The name, in the legend and for a screen reader.
- `List<double> values`: Its figures.
- `Color? color`: The colour; null takes the next of Gloss's five: jade, blue, amber, violet and rose.

Used with it: [`GlossButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [GlossSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          GlossButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
