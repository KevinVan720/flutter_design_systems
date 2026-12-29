# Bar chart: `RetroDesktopBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`RetroDesktopLineChart`](line-chart.md) for many values over time.
- [`RetroDesktopPieChart`](pie-chart.md) for the parts of a whole.
- [`RetroDesktopHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`RetroDesktopBarChart(…)`

- `required String semanticLabel`: Names the chart and period.
- `required List<RetroDesktopChartSeries> series`: The series name and ordered measurements.
- `List<String> labels = const []`: A label for each position along the horizontal axis.
- `double height = 180`: Sets the plot height.
- `String Function(double)? format`: Formats numeric readings.
- `String? summary`: What the chart says, for a screen reader.
- `bool loading = false`: Whether the values are still coming.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`RetroDesktopChartSeries(label, values)`

- `String label`: The visible or accessible name of this part.
- `List<double?> values`: The values plotted in their supplied order.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$period · monthly orders'),
            const SizedBox(height: 12),
            RetroDesktopBarChart(
              labels: months,
              series: [RetroDesktopChartSeries('Orders', orders)],
              semanticLabel: '$period monthly orders',
            ),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(alternate ? 'Show Q1' : 'Show Q2'),
              onPressed: () => setState(() => alternate = !alternate),
            ),
          ],
        ),
      ),
    ),
  );
}
```
