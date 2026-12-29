# Bar chart: `KeycapBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`KeycapLineChart`](line-chart.md) for many values over time.
- [`KeycapDonutChart`](pie-chart.md) for the parts of a whole.
- [`KeycapHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`KeycapBarChart(…)`

- `required List<String> labels`: The labels along the foot, one per bar group.
- `required List<KeycapChartSeries> series`: The series.
- `required String semanticLabel`: What it shows, for a screen reader.
- `double height = 200`: Its height, the labels included.
- `String Function(double)? valueText`: How a value reads, with its unit ("4 h", "€12"); plain figures in the reader's digits when null.
- `bool loading = false`: Whether its values are on their way.
- `Widget? empty`: What the well says with nothing to show.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`KeycapChartSeries(label, values, …)`

- `String label`: Its name, for the legend and a screen reader.
- `List<double> values`: Its values, one per label of the chart.
- `Color? color`: Its colour; the case's next series colour when null.

Used with it: [`KeycapButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapBarChart(
            height: 160,
            labels: months,
            series: [KeycapChartSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
