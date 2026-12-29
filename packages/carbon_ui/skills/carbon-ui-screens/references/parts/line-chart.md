# Line chart: `CarbonLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`CarbonBarChart`](bar-chart.md) for a few separate amounts.
- [`CarbonAreaChart`](area-chart.md) for an amount that adds up.
- [`CarbonSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`CarbonLineChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required String semanticLabel`: The chart's name, for a screen reader.
- `CarbonChartXAxis xAxis = RawChartXAxis.linear`: How x reads.
- `List<String>? categories`: The categories' names, with `RawChartXAxis.band`.
- `String Function(double)? formatX`: An x value as text.
- `String Function(double)? formatY`: A y value as text.
- `bool yIncludesZero = false`: Whether the y axis starts at 0.
- `double height = 220`: Its height.
- `String? semanticSummary`: What it shows, in a sentence, for a screen reader.
- `ValueChanged<CarbonChartPointRef?>? onActivePointChanged`: Called as a point is picked (null when none is).
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

Used with it: [`CarbonButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonLineChart(
            height: 160,
            // The days, 1 to 4 (the x values count from 0).
            formatX: (x) => x == x.roundToDouble() ? '${x.toInt() + 1}' : '',
            series: [
              RawChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    RawChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
