# Bar chart: `Fluent2BarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`Fluent2LineChart`](line-chart.md) for many values over time.
- [`Fluent2PieChart`](pie-chart.md) for the parts of a whole.
- [`Fluent2Heatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`Fluent2BarChart(…)`

- `required List<Fluent2Bar> bars`: Pairs a month name with its order count.
- `int? highlight`: The bar drawn in the full hue; null draws them all full.
- `ValueChanged<int>? onHighlight`: Told the bar pressed; null leaves the bars still.
- `Fluent2ChartHue hue = Fluent2ChartHue.brand`: The bars' colour.
- `double height = 160`: Sets the plot height.
- `String? semanticLabel`: Names the chart and period.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`Fluent2Bar(label, value, …)`

- `String label`: The bar's name, beside or under it.
- `double value`: The bar's value.
- `String? valueText`: The value's words; null prints `value`.

`Fluent2ChartHue`: `brand`, `cornflower`, `pumpkin`, `magenta`, `forest`, `lavender`, `neutral`

Used with it: [`Fluent2Button`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2BarChart(
            bars: [
              for (var i = 0; i < orders.length; i++)
                Fluent2Bar(months[i], orders[i]),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
