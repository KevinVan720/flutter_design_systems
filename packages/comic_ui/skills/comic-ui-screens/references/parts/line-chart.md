# Line chart: `ComicLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`ComicBarChart`](bar-chart.md) for a few separate amounts.
- [`ComicAreaChart`](area-chart.md) for an amount that adds up.
- [`ComicSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`ComicLineChart(…)`

- `required String semanticLabel`: Names the chart and period.
- `required List<ComicChartSeries> series`: The series name and ordered measurements.
- `List<String> labels = const []`: A label for each position along the horizontal axis.
- `ComicChartBand? band`: See `ComicChart.band`.
- `String? summary`: See `ComicChart.summary`.
- `double height = 180`: Sets the plot height.
- `RawChartValueFormat? valueFormat`: How the readings are written: a RawChartValueFormat (suffix, decimals), in the reader's digits.
- `bool loading = false`: See `ComicChart.loading`.
- `String? empty`: See `ComicChart.empty`.
- `bool showTableToggle = false`: See `ComicChart.showTableToggle`.
- `String? labelHeader`: See `ComicChart.labelHeader`.

## Its pieces

`ComicChartBand(low, high, …)`

- `double low`: The band's low limit, inclusive.
- `double high`: The band's high limit, inclusive.
- `String? label`: Legend text.

`ComicChartSeries(label, values)`

- `String label`: Its legend and accessible name.
- `List<double?> values`: Values in point order; null is a gap.

Used with it: [`ComicButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          ComicLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [ComicChartSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          ComicButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
