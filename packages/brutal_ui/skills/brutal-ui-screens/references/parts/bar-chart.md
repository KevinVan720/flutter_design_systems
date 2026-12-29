# Bar chart: `BrutalBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`BrutalLineChart`](line-chart.md) for many values over time.
- [`BrutalPieChart`](pie-chart.md) for the parts of a whole.
- [`BrutalHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`BrutalBarChart(…)`

- `required List<String> labels`: A label for each position along the horizontal axis.
- `required List<BrutalSeries> series`: The series name and ordered measurements.
- `required String semanticLabel`: Names the chart and period.
- `double height = 220`: Sets the plot height.
- `RawChartValueFormat valueFormat = const RawChartValueFormat()`: How a value is written on the value axis and in what a screen reader hears: in the reader's digits, each tick at its scale's decimals, with a unit (`RawChartValueFormat(suffix: ' h')`).
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the labels are: "Month"); none when null.

## Its pieces

`BrutalSeries(label, values, …)`

- `String label`: Its name, in the legend.
- `List<double> values`: Its values, left to right.
- `Color? color`: Its colour; null takes the next of blue, pink, the lead block's colour, violet and the signal: the look's block colours, each edged in text colour and set on its hard shadow.

Used with it: [`BrutalButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalBarChart(
            labels: months,
            series: [BrutalSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          BrutalButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
