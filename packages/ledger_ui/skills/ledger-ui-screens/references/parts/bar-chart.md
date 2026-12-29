# Bar chart: `LedgerMonthBars`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`LedgerMonthLine`](line-chart.md) for many values over time.
- [`LedgerPieChart`](pie-chart.md) for the parts of a whole.
- [`LedgerHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`LedgerMonthBars(…)`

- `required List<double> values`: One order count per month.
- `LedgerChartBracket? bracket`: A bracket over a run of the bars.
- `List<LedgerChartMark> marks = const []`: Each mark's `LedgerChartMark.day` is a bar's index.
- `LedgerGaugeTone tone = LedgerGaugeTone.accent`: How the bars are coloured; green by default.
- `double? high`: The plot's ceiling; null takes the tallest bar's.
- `List<String>? months`: Month names in data order.
- `double? height`: Sets the plot height.
- `String? semanticLabel`: Spoken summary of the series.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`LedgerChartBracket(first, last, text)`

- `int first`: The first bar's index.
- `int last`: The last bar's index.
- `String text`: The bracket's text, its `**strong**` run in the text colour.

`LedgerChartMark(day, text, …)`

- `int day`: The day of the month (its index on a month's bars).
- `String text`: The mark's text.
- `bool below = false`: Whether the text stands under the point (a card's payment) rather than over it.

`LedgerGaugeTone`: `ink`, `accent`

Used with it: [`LedgerButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
          LedgerMonthBars(
            values: orders,
            months: months,
            semanticLabel:
                '$period monthly orders: ${orders.map((v) => v.round()).join(', ')}',
          ),
          const SizedBox(height: 12),
          LedgerButton(
            Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
