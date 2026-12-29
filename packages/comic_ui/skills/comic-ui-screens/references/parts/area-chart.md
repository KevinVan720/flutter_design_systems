# Area chart: `ComicAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`ComicLineChart`](line-chart.md) for a value that rises and falls.
- [`ComicBarChart`](bar-chart.md) for separate amounts.

## How it is made

`ComicAreaChart(…)`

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

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:comic_ui/comic_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});
  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get totals =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · cumulative spending'),
          const SizedBox(height: 12),
          ComicAreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [ComicChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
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
