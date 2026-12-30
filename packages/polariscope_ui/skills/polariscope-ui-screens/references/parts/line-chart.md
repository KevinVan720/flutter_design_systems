# Line chart: `PolariscopeLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`PolariscopeBarChart`](bar-chart.md) for a few separate amounts.
- [`PolariscopeAreaChart`](area-chart.md) for an amount that adds up.
- [`PolariscopeSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`PolariscopeLineChart(…)`

- `required List<RawChartSeries> series`: The series: each a `PolariscopeChartSeries` with a label and its points.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `PolariscopeChartXAxis xAxis = RawChartXAxis.linear`: What the x values are.
- `List<String>? categories`: The names along the x axis, one per point.
- `String Function(double)? formatX`: Writes an x value.
- `String Function(double)? formatY`: How a value is written on the axis and in the readout.
- `bool yIncludesZero = false`: Whether the y scale starts at zero.
- `double height = 220`: The chart's height.
- `String? semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `ValueChanged<PolariscopeChartPointRef?>? onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `String? emptyLabel`: Shown when there are no values; a text in the app's language when null.

Used with it: [`PolariscopeButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          const SizedBox(height: 8),
          PolariscopeLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              PolariscopeChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    PolariscopeChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          PolariscopeButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
