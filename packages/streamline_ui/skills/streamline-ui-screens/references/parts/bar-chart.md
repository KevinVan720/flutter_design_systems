# Bar chart: `StreamlineBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`StreamlineLineChart`](line-chart.md) for many values over time.
- [`StreamlineDonutChart`](pie-chart.md) for the parts of a whole.
- [`StreamlineHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`StreamlineBarChart(…)`

- `required List<RawChartSeries> series`: The series: each a `StreamlineChartSeries` with a label and its points. Each series has its own glass and its own casting, plain or ribbed, so two series differ without colour.
- `required List<String> categories`: The names along the x axis, one per point.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `int? highlightedIndex`: A category to mark as today: a chrome cap and a bold name, never lit.
- `String Function(double)? formatY`: How a value is written on the axis and in the readout.
- `double height = 230`: The chart's height.
- `String? semanticSummary`: A sentence a screen reader gives after the label.
- `ValueChanged<StreamlineChartPointRef?>? onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `String? emptyLabel`: What shows when there are no points.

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
