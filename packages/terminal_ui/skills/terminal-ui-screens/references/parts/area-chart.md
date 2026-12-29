# Area chart: `TermAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`TermLineChart`](line-chart.md) for a value that rises and falls.
- [`TermBarChart`](bar-chart.md) for separate amounts.

## How it is made

`TermAreaChart(…)`

- `required List<TermSeries> series`: Named measurements in chronological order.
- `int lines = 8`: Number of text rows in the plot.
- `double? min`: The value at the foot; null: 0.
- `double? max`: The value at the top; null: the most.
- `(String, String)? xLabels`: Labels at the beginning and end of the plot.
- `String? semanticLabel`: Names the series and period.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`TermSeries(…)`

- `required String label`: Its name, in the key.
- `required List<double> values`: Its values, evenly spaced, oldest first.
- `Color? color`: Its text colour; null: the next of the palette's colours, the accent first.

Used with it: [`TermButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});
  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get totals =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · cumulative spending'),
          const SizedBox(height: 12),
          TermAreaChart(
            series: [TermSeries(label: 'Spent', values: totals)],
            xLabels: ('Day 1', 'Day 4'),
            lines: 6,
            semanticLabel: '$period cumulative spending',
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
