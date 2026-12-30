# Area chart: `GlossAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`GlossLineChart`](line-chart.md) for a value that rises and falls.
- [`GlossBarChart`](bar-chart.md) for separate amounts.

## How it is made

`GlossAreaChart(…)`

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

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossAreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [GlossSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          GlossButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
