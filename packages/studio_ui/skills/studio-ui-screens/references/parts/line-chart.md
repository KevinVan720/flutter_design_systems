# Line chart: `StudioLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`StudioBarChart`](bar-chart.md) for a few separate amounts.
- [`StudioAreaChart`](area-chart.md) for an amount that adds up.
- [`StudioSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`StudioLineChart(…)`

- `required List<String> labels`: A label for each position along the horizontal axis.
- `required List<StudioSeries> series`: The series name and ordered measurements.
- `required String semanticLabel`: Names the chart and period.
- `double height = 220`: Sets the plot height.
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`StudioSeries(label, values, …)`

- `String label`: Its name, in the legend.
- `List<double> values`: One value per step.
- `Color? color`: Its light; by default by its place.

Used with it: [`StudioButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:studio_ui/studio_ui.dart';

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
          StudioLineChart(
            labels: const ['1', '2', '3', '4'],
            series: [StudioSeries('Balance', balances)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          StudioButton(
            Text(alternate ? 'Show January' : 'Show February'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
