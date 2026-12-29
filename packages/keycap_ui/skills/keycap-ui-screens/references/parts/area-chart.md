# Area chart: `KeycapAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`KeycapLineChart`](line-chart.md) for a value that rises and falls.
- [`KeycapBarChart`](bar-chart.md) for separate amounts.

## How it is made

`KeycapAreaChart(…)`

- `required List<String> labels`: The labels along the foot, one per value.
- `required List<KeycapChartSeries> series`: The series.
- `required String semanticLabel`: What it shows, for a screen reader.
- `double height = 200`: Its height, the labels included.
- `String Function(double)? valueText`: How a value reads, with its unit ("4 h", "€12"); plain figures in the reader's digits when null.
- `bool loading = false`: Whether its values are on their way.
- `Widget? empty`: What the well says with nothing to show.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`KeycapChartSeries(label, values, …)`

- `String label`: Its name, for the legend and a screen reader.
- `List<double> values`: Its values, one per label of the chart.
- `Color? color`: Its colour; the case's next series colour when null.

Used with it: [`KeycapButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapAreaChart(
            height: 160,
            labels: const ['1', '2', '3', '4'],
            series: [KeycapChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
          ),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
