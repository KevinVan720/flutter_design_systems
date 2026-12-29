# Area chart: `ApplianceAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`ApplianceLineChart`](line-chart.md) for a value that rises and falls.
- [`ApplianceBarChart`](bar-chart.md) for separate amounts.

## How it is made

`ApplianceAreaChart(…)`

- `required List<String> labels`: A label for each position along the horizontal axis.
- `required List<ApplianceChartSeries> series`: The series name and ordered measurements.
- `required String semanticLabel`: Names the chart and period.
- `double height = 200`: Sets the plot height.
- `String Function(double)? valueText`: Formats a value in the chart readout.
- `bool loading = false`: Whether its readings are still coming.
- `String? emptyLabel`: What the window says when there are no readings; null reads the reader's word for empty ("Empty").
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`ApplianceChartSeries(label, values, …)`

- `String label`: Its name, in the legend and the readout.
- `List<double> values`: Its values, in the labels' order.
- `Color? color`: Its trace's light; null takes the next of the display's.

Used with it: [`ApplianceButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceAreaChart(
            labels: const ['1', '2', '3', '4'],
            series: [ApplianceChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
