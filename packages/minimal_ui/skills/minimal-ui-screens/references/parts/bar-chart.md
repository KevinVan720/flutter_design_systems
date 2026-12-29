# Bar chart: `MinimalBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`MinimalLineChart`](line-chart.md) for many values over time.
- [`MinimalPieChart`](pie-chart.md) for the parts of a whole.
- [`MinimalHeatmap.grid`](heatmap.md) for amounts in rows and columns.

## How it is made

`MinimalBarChart(values, …)`

- `List<double> values`: Bar heights in reading order.
- `List<String>? labels`: A month name for each bar.
- `double? height`: Sets the plot height.
- `int? highlight`: The bar drawn in the full text colour; null takes the highest.
- `ValueChanged<int>? onBarPressed`: Makes every bar a control that reports its index.
- `String? semanticLabel`: Names the chart and period.
- `String Function(double)? format`: Writes a bar's value as a screen reader hears it, with its unit (`2h 30m`); null writes the figure in the reader's digits.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

Used with it: [`MinimalButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalBarChart(
            orders,
            labels: months,
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
