# Bar chart: `SketchBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`SketchLineChart`](line-chart.md) for many values over time.
- [`SketchPieChart`](pie-chart.md) for the parts of a whole.
- [`SketchHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`SketchBarChart(…)`

- `required List<RawChartSeries> series`: The series; a point's x is its category's index.
- `required List<String> categories`: The categories' names.
- `required String semanticLabel`: The chart's name, for a screen reader.
- `String Function(double)? formatY`: A value as text.
- `double height = 220`: Its height.
- `String? semanticSummary`: What it shows, in a sentence, for a screen reader.
- `ValueChanged<SketchChartPointRef?>? onActivePointChanged`: Called as a category is picked (null when none is).
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

Used with it: [`SketchButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
          SketchBarChart(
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
          SketchButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
