# Area chart: `NeumorphicAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`NeumorphicLineChart`](line-chart.md) for a value that rises and falls.
- [`NeumorphicBarChart`](bar-chart.md) for separate amounts.

## How it is made

`NeumorphicAreaChart(…)`

- `required String semanticLabel`: Names the chart and period.
- `required List<NeumorphicChartSeries> series`: The series name and ordered measurements.
- `List<String> labels = const []`: A label for each position along the horizontal axis.
- `NeumorphicChartBand? band`: An optional shaded reference interval.
- `String? summary`: An optional spoken summary of the chart.
- `double height = 180`: Sets the plot height.
- `String Function(double)? format`: Formats numeric readings.
- `bool loading = false`: Whether the series are still on their way: the well holds a skeleton of the plot.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`NeumorphicChartBand(low, high, …)`

- `double low`: The lower bound of the shaded interval.
- `double high`: The upper bound of the shaded interval.
- `String? label`: An optional name for the shaded interval.

`NeumorphicChartSeries(label, values)`

- `String label`: The series name used in the legend and semantics.
- `List<double?> values`: Ordered samples; null or non-finite values leave a gap.

Used with it: [`NeumorphicButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicAreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [NeumorphicChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
