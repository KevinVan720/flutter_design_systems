# Bar chart: `LacquerBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`LacquerLineChart`](line-chart.md) for many values over time.
- [`LacquerPieChart`](pie-chart.md) for the parts of a whole.
- [`LacquerHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`LacquerBarChart(…)`

- `required List<RawChartSeries> series`: The data: each point's x its category's index.
- `required List<String> categories`: The categories' names, in order.
- `required String semanticLabel`: The chart's name, said first.
- `String Function(double)? formatY`: The values as text; null: the reader's numbers.
- `double height = 220`: The chart's height.
- `String? semanticSummary`: What a screen reader hears of the data; null: a sentence built from it.
- `ValueChanged<LacquerChartPointRef?>? onActivePointChanged`: The picked bar changed (null: none).
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

Used with it: [`LacquerButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
          LacquerBarChart(
            height: 160,
            categories: months,
            series: [
              RawChartSeries(
                label: 'Orders',
                points: [
                  for (final (i, y) in orders.indexed)
                    RawChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          LacquerButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
