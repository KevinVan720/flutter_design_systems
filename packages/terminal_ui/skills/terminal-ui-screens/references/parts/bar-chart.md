# Bar chart: `TermBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`TermLineChart`](line-chart.md) for many values over time.
- [`TermHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`TermBarChart(…)`

- `required List<(String, double)> bars`: Month names paired with their counts.
- `double? max`: The value a full bar stands for; null: the largest.
- `String? unit`: Unit shown next to each value.
- `String? semanticLabel`: Names the series and period.
- `bool showTableToggle = false`: Whether a disclosure under the chart opens its values as a table for anyone; without it a screen reader's "Show data table" still opens it.
- `String? labelHeader`: The heading of the table's first column, the one that names each bar (`service`); blank when null.
- `RawChartInteraction interaction = RawChartInteraction.tapOnly`: Which touches and clicks pick a bar.

Used with it: [`TermButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          TermBarChart(
            bars: [
              for (var i = 0; i < orders.length; i++) (months[i], orders[i]),
            ],
            unit: 'orders',
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          TermButton(
            label: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
