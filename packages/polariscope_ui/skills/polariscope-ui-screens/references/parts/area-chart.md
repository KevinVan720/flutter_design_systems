# Area chart: `PolariscopeAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`PolariscopeLineChart`](line-chart.md) for a value that rises and falls.
- [`PolariscopeBarChart`](bar-chart.md) for separate amounts.

## How it is made

`PolariscopeAreaChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader.
- `PolariscopeChartXAxis xAxis = RawChartXAxis.linear`: What the x values are.
- `List<String>? categories`: The names of whole x values, as days or months.
- `String Function(double)? formatX`: Writes an x value.
- `String Function(double)? formatY`: Writes a y value.
- `double height = 220`: Its height.
- `String? semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `ValueChanged<PolariscopeChartPointRef?>? onActivePointChanged`: Called with the picked point, or with null when none is picked any more.
- `String? emptyLabel`: Shown when there are no values; a text in the app's language when null.

Used with it: [`PolariscopeButton`](button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          const SizedBox(height: 8),
          PolariscopeAreaChart(
            height: 180,
            categories: const ['1', '2', '3', '4'],
            series: [
              PolariscopeChartSeries(
                label: 'Spent',
                points: [
                  for (final (i, y) in totals.indexed)
                    PolariscopeChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period cumulative spending',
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
