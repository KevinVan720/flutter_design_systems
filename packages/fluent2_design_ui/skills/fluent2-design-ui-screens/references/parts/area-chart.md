# Area chart: `Fluent2AreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`Fluent2LineChart`](line-chart.md) for a value that rises and falls.
- [`Fluent2BarChart`](bar-chart.md) for separate amounts.

## How it is made

`Fluent2AreaChart(…)`

- `required List<Fluent2ChartSeries> series`: The series name and ordered measurements.
- `required List<String> labels`: A label for each position along the horizontal axis.
- `String? semanticLabel`: Names the chart and period.
- `double height = 200`: Sets the plot height.
- `String Function(double)? valueLabel`: A value's words; null says the number.
- `Color? background`: The colour it stands on (the marks' ring); null is the surface.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`Fluent2ChartSeries(name, values, …)`

- `String name`: What it is; its legend entry and its card's line.
- `List<double> values`: Its value at each label, the same count as the chart's labels.
- `Fluent2ChartHue? hue`: Its colour; null takes the next of the fixed order, or the brand when it stands alone.

Used with it: [`Fluent2Button`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2AreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [Fluent2ChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
