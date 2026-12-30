# Bar chart: `PolariscopeBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`PolariscopeLineChart`](line-chart.md) for many values over time.
- [`PolariscopeDonutChart`](pie-chart.md) for the parts of a whole.
- [`PolariscopeHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`PolariscopeBarChart(…)`

- `required List<RawChartSeries> series`: The series: each a `PolariscopeChartSeries` with a label and its points.
- `required List<String> categories`: The names along the x axis, one per point.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `String Function(double)? formatY`: How a value is written on the axis and in the readout.
- `double height = 220`: The chart's height.
- `String? semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `ValueChanged<PolariscopeChartPointRef?>? onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `String? emptyLabel`: Shown when there are no values; a text in the app's language when null.

Used with it: [`PolariscopeButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeBarChart(
            height: 180,
            categories: months,
            series: [
              PolariscopeChartSeries(
                label: 'Orders',
                points: [
                  for (final (i, y) in orders.indexed)
                    PolariscopeChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          PolariscopeButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
