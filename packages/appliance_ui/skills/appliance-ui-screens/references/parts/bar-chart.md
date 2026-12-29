# Bar chart: `ApplianceBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`ApplianceLineChart`](line-chart.md) for many values over time.
- [`ApplianceDonutChart`](pie-chart.md) for the parts of a whole.
- [`ApplianceHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`ApplianceBarChart(…)`

- `required List<String> labels`: A label for each position along the horizontal axis.
- `required List<ApplianceChartSeries> series`: The series name and ordered measurements.
- `required String semanticLabel`: Names the chart and period.
- `double height = 200`: Sets the plot height.
- `String Function(double)? valueText`: Formats a value in the chart readout.
- `bool loading = false`: Whether its readings are still coming.
- `String? emptyLabel`: What the window says when there are no readings; null reads the reader's word for empty ("Empty").
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`ApplianceChartSeries(label, values, …)`

- `String label`: Its name, in the legend and the readout.
- `List<double> values`: Its values, in the labels' order.
- `Color? color`: Its trace's light; null takes the next of the display's.

Used with it: [`ApplianceButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceBarChart(
            labels: months,
            series: [ApplianceChartSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
