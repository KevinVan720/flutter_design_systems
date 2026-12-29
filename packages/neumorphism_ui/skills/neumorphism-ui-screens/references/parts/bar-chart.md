# Bar chart: `NeumorphicBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`NeumorphicLineChart`](line-chart.md) for many values over time.
- [`NeumorphicPieChart`](pie-chart.md) for the parts of a whole.
- [`NeumorphicHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`NeumorphicBarChart(…)`

- `required String semanticLabel`: Names the chart and period.
- `required List<NeumorphicChartSeries> series`: The series name and ordered measurements.
- `List<String> labels = const []`: A label for each position along the horizontal axis.
- `NeumorphicChartBand? band`: An optional shaded reference interval.
- `String? summary`: An optional spoken summary of the chart.
- `double height = 180`: Sets the plot height.
- `String Function(double)? format`: Formats numeric readings.
- `bool loading = false`: Whether the series are still on their way: the well holds a skeleton of the plot.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`NeumorphicChartBand(low, high, …)`

- `double low`: The lower bound of the shaded interval.
- `double high`: The upper bound of the shaded interval.
- `String? label`: An optional name for the shaded interval.

`NeumorphicChartSeries(label, values)`

- `String label`: The series name used in the legend and semantics.
- `List<double?> values`: Ordered samples; null or non-finite values leave a gap.

Used with it: [`NeumorphicButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicBarChart(
            labels: months,
            series: [NeumorphicChartSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
