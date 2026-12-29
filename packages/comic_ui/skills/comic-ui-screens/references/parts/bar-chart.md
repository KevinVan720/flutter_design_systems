# Bar chart: `ComicBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`ComicLineChart`](line-chart.md) for many values over time.
- [`ComicPieChart`](pie-chart.md) for the parts of a whole.
- [`ComicHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`ComicBarChart(…)`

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

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:comic_ui/comic_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});
  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
  bool alternate = false;

  String get period => alternate ? 'Q2' : 'Q1';

  List<double> get orders =>
      alternate ? const [18, 10, 24] : const [12, 20, 16];

  List<String> get months =>
      alternate ? const ['Apr', 'May', 'Jun'] : const ['Jan', 'Feb', 'Mar'];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · monthly orders'),
          const SizedBox(height: 12),
          ComicBarChart(
            labels: months,
            series: [ComicChartSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          ComicButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
