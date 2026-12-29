# Area chart: `RetroDesktopAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`RetroDesktopLineChart`](line-chart.md) for a value that rises and falls.
- [`RetroDesktopBarChart`](bar-chart.md) for separate amounts.

## How it is made

`RetroDesktopAreaChart(…)`

- `required String semanticLabel`: Names the chart and period.
- `required List<RetroDesktopChartSeries> series`: The series name and ordered measurements.
- `List<String> labels = const []`: A label for each position along the horizontal axis.
- `double height = 180`: Sets the plot height.
- `String Function(double)? format`: Formats numeric readings.
- `String? summary`: What the chart says, for a screen reader.
- `bool loading = false`: Whether the values are still coming.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`RetroDesktopChartSeries(label, values)`

- `String label`: The visible or accessible name of this part.
- `List<double?> values`: The values plotted in their supplied order.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$period · cumulative spending'),
            const SizedBox(height: 12),
            RetroDesktopAreaChart(
              labels: const ['1', '2', '3', '4'],
              series: [RetroDesktopChartSeries('Spent', totals)],
              semanticLabel: '$period cumulative spending',
            ),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(alternate ? 'Show January' : 'Show February'),
              onPressed: () => setState(() => alternate = !alternate),
            ),
          ],
        ),
      ),
    ),
  );
}
```
