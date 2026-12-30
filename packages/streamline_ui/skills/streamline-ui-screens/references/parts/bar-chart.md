# Bar chart: `StreamlineBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`StreamlineLineChart`](line-chart.md) for many values over time.
- [`StreamlineDonutChart`](pie-chart.md) for the parts of a whole.
- [`StreamlineHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`StreamlineBarChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required List<String> categories`: The categories, in order.
- `required String semanticLabel`: The name for a screen reader.
- `int? highlightedIndex`: The index of the category to mark, with the accent colour and a bold name, as today; null marks none.
- `String Function(double)? formatY`: Writes a value.
- `double height = 230`: The height of the chart.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `ValueChanged<StreamlineChartPointRef?>? onActivePointChanged`: Called with the picked bar, or with null when none is picked any more.
- `String? emptyLabel`: The text in a chart without values; null says "No results" in the user's language.

Used with it: [`StreamlineButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          const SizedBox(height: 8),
          StreamlineBarChart(
            height: 180,
            categories: months,
            series: [
              StreamlineChartSeries(
                label: 'Orders',
                points: [
                  for (final (i, y) in orders.indexed)
                    StreamlineChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          StreamlineButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
