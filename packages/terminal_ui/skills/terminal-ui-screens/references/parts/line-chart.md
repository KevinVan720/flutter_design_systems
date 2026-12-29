# Line chart: `TermLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`TermBarChart`](bar-chart.md) for a few separate amounts.
- [`TermAreaChart`](area-chart.md) for an amount that adds up.
- [`TermSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`TermLineChart(…)`

- `required List<TermSeries> series`: Named measurements in chronological order.
- `int lines = 8`: Number of text rows in the plot.
- `double? min`: The value at the foot; null: the least (an area's: 0).
- `double? max`: The value at the top; null: the most.
- `(String, String)? xLabels`: Labels at the beginning and end of the plot.
- `String? semanticLabel`: Names the series and period.
- `bool showTableToggle = false`: Whether a disclosure under the chart opens its values as a table for anyone; without it a screen reader's "Show data table" still opens it.
- `String? labelHeader`: The heading of the table's first column, the one that names each point (`day`); blank when null.

## Its pieces

`TermSeries(…)`

- `required String label`: Its name, in the key.
- `required List<double> values`: Its values, evenly spaced, oldest first.
- `Color? color`: Its text colour; null: the next of the palette's colours, the accent first.

Used with it: [`TermButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});
  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get balances =>
      alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · daily balance'),
          const SizedBox(height: 12),
          TermLineChart(
            series: [TermSeries(label: 'Balance', values: balances)],
            xLabels: ('Day 1', 'Day 4'),
            lines: 6,
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          TermButton(
            label: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
