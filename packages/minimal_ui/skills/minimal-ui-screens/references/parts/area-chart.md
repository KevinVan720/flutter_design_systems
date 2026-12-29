# Area chart: `MinimalAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`MinimalLineChart`](line-chart.md) for a value that rises and falls.
- [`MinimalBarChart`](bar-chart.md) for separate amounts.

## How it is made

`MinimalAreaChart(…)`

- `required List<MinimalChartSeries> series`: The series name and ordered measurements.
- `List<String>? labels`: A label for each position along the horizontal axis.
- `double? height`: Sets the plot height.
- `bool loading = false`
- `String? emptyLabel`: What a chart with no values says.
- `String? semanticLabel`: Names the chart and period.
- `String Function(double)? format`: Formats numeric readings.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`MinimalChartSeries(name, values, …)`

- `String name`: What it measures, in the legend.
- `List<double> values`: Its values, one per label.
- `Color? color`: Its colour; null takes the next of the chart's.

Used with it: [`MinimalButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalAreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [MinimalChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
