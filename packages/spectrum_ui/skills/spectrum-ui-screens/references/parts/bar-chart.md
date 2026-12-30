# Bar chart: `SpectrumBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`SpectrumLineChart`](line-chart.md) for many values over time.
- [`SpectrumDonutChart`](pie-chart.md) for the parts of a whole.
- [`SpectrumHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`SpectrumBarChart(…)`

- `required List<RawChartSeries> series`: The data. Each `SpectrumChartSeries` has a label and its points.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `required List<String> categories`: The labels along the horizontal axis, one for each column.
- `bool horizontal = false`: Whether the categories run down and their amounts across: for long names, or many of them.
- `double? height`: The height of the chart.
- `SpectrumChartValueFormat? valueFormat`: How values are written on the axis and above the picked column.
- `SpectrumChartPointRef? highlighted`: The point that has the accent while none is picked: the one of today, the one that is still running.
- `String? semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `SpectrumChartInteraction interaction = SpectrumChartInteraction.tapAndDrag`: Which touches and clicks pick a point.
- `String? emptyLabel`: What stands in the plot while there are no values; null, the reader's words for "no results".
- `ValueChanged<SpectrumChartPointRef?>? onActivePointChanged`: Called with the picked column as the pointer or the arrow keys move.
- `VoidCallback? onShowTable`: Shows the data as a table: offered to a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`SpectrumButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});
  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
  bool alternate = false;
  String get period => alternate ? 'Q2' : 'Q1';
  List<double> get orders =>
      alternate ? const [18, 10, 24] : const [12, 20, 16];
  List<String> get months =>
      alternate ? const ['Apr', 'May', 'Jun'] : const ['Jan', 'Feb', 'Mar'];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · monthly orders'),
          const SizedBox(height: 8),
          SpectrumBarChart(
            height: 180,
            categories: months,
            series: [
              SpectrumChartSeries(
                label: 'Orders',
                points: [
                  for (final (i, y) in orders.indexed)
                    SpectrumChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          SpectrumButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
