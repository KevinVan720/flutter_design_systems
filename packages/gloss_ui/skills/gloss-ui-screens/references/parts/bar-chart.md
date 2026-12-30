# Bar chart: `GlossBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`GlossLineChart`](line-chart.md) for many values over time.
- [`GlossPieChart`](pie-chart.md) for the parts of a whole.
- [`GlossHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`GlossBarChart(…)`

- `required List<String> labels`: A label for each position along the horizontal axis.
- `required List<GlossSeries> series`: The series name and ordered measurements.
- `required String semanticLabel`: Names the chart and period.
- `double height = 200`: Sets the plot height.
- `RawChartValueFormat? valueFormat`: How a value is written on the value axis and in what a screen reader hears: in the reader's digits, each tick at its scale's decimals, with a unit (`RawChartValueFormat(suffix: ' h')`); null: the figure, compact past a thousand (1.2k).
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the `labels` are: "Month"); none when null.

## Its pieces

`GlossSeries(label, values, …)`

- `String label`: Its name, in the legend and for a screen reader.
- `List<double> values`: Its figures.
- `Color? color`: Its gel; null: the next in Gloss's set (jade, then a blue, an amber, a violet and a rose turned from it).

Used with it: [`GlossButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossBarChart(
            labels: months,
            series: [GlossSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          GlossButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
