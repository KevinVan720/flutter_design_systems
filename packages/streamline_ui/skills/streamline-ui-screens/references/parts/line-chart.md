# Line chart: `StreamlineLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`StreamlineBarChart`](bar-chart.md) for a few separate amounts.
- [`StreamlineAreaChart`](area-chart.md) for an amount that adds up.
- [`StreamlineSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`StreamlineLineChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader.
- `StreamlineChartXAxis xAxis = RawChartXAxis.linear`: What the x values are.
- `List<String>? categories`: The names of whole x values, as days or months.
- `String Function(double)? formatX`: Writes an x value.
- `String Function(double)? formatY`: Writes a y value.
- `bool yIncludesZero = false`: Whether the y scale starts at zero.
- `double height = 230`: The height of the chart.
- `String? semanticSummary`: A sentence on what the data shows, for a screen reader; null makes one from the data.
- `ValueChanged<StreamlineChartPointRef?>? onActivePointChanged`: Called with the picked point, or with null when none is picked any more.
- `String? emptyLabel`: The text in a chart without values; null says "No results" in the user's language.

Used with it: [`StreamlineButton`](button.md).

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          StreamlineLineChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              StreamlineChartSeries(
                label: 'Balance',
                points: [
                  for (final (i, y) in balances.indexed)
                    StreamlineChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          StreamlineButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
