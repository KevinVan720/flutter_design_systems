# Bar chart: `ComicBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`ComicLineChart`](line-chart.md) for many values over time.
- [`ComicPieChart`](pie-chart.md) for the parts of a whole.
- [`ComicHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`ComicBarChart(…)`

- `required String semanticLabel`: The name for a screen reader.
- `required List<ComicChartSeries> series`: The series.
- `List<String> labels = const []`: The labels below the chart, one for each value.
- `ComicChartBand? band`: A range behind the values.
- `String? summary`: A sentence for a screen reader, in place of all the values.
- `double height = 180`: The height of the chart, without the labels and the legend.
- `RawChartValueFormat? valueFormat`: How a value is written, with a unit if you like (`RawChartValueFormat(suffix: ' h')`); as a whole number when null.
- `bool loading = false`: Whether the values are still loading.
- `String? empty`: The text when there are no values; "Nothing to show yet" in the app's language when null.
- `bool showTableToggle = false`: Whether a section below the chart shows its values as a table.
- `String? labelHeader`: The heading of the table's first column, such as "Month"; null for none.

## Its pieces

`ComicChartBand(low, high, …)`

- `double low`: The lowest value.
- `double high`: The highest value.
- `String? label`: The text in the legend.

`ComicChartSeries(label, values)`

- `String label`: The name, for the legend and a screen reader.
- `List<double?> values`: The values, one for each label of the chart; null leaves a gap.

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
