# Line chart: `RetroDesktopLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`RetroDesktopBarChart`](bar-chart.md) for a few separate amounts.
- [`RetroDesktopAreaChart`](area-chart.md) for an amount that adds up.
- [`RetroDesktopSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`RetroDesktopLineChart(…)`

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

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$period · daily balance'),
            const SizedBox(height: 12),
            RetroDesktopLineChart(
              labels: const ['1', '2', '3', '4'],
              series: [RetroDesktopChartSeries('Balance', balances)],
              semanticLabel: '$period daily balance',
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
