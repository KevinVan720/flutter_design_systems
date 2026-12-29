# Bar chart: `ClayBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`ClayLineChart`](line-chart.md) for many values over time.
- [`ClayPieChart`](pie-chart.md) for the parts of a whole.
- [`ClayHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`ClayBarChart(…)`

- `required List<RawChartSeries> series`: The data: each point's x its category's index.
- `required List<String> categories`: The x axis's category names, in reading order.
- `required String semanticLabel`: The chart's name, said first.
- `String Function(double)? formatY`: The values in words; null: the reader's numbers.
- `double height = 220`: The plot's height.
- `String? semanticSummary`: What a screen reader hears of the data; null: a sentence built from it.
- `ValueChanged<RawChartPointRef?>? onActivePointChanged`: The picked bar changed.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

Used with it: [`ClayButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayBarChart(
            categories: months,
            series: [
              ClayChartSeries(
                label: 'Orders',
                points: [
                  for (final (i, v) in orders.indexed)
                    ClayChartPoint(i.toDouble(), v),
                ],
              ),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          ClayButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
