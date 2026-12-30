# Bar chart: `AntBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`AntLineChart`](line-chart.md) for many values over time.
- [`AntPieChart`](pie-chart.md) for the parts of a whole.
- [`AntHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`AntBarChart(…)`

- `required List<RawChartSeries> series`: The data, each series in order along x.
- `required String semanticLabel`: The chart's name for a screen reader, which then says what the data shows.
- `required List<String> categories`: The names of the x values, where these are categories: a point's x is then its category's place, from 0.
- `bool horizontal = false`: Whether the categories run down and their amounts across: for long names, or many of them.
- `bool showValues = false`: Whether each amount stands over its column, or after its row. They are left out where one is wider than its column has room for.
- `double? height`: How high it is, without its legend.
- `AntChartValueFormat? valueFormat`: How values are written, on the axis, over a picked point and for a screen reader.
- `AntChartPointRef? highlighted`: The point that has the accent while none is picked: the one of today, the one that is still running.
- `String? semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `AntChartInteraction interaction = AntChartInteraction.tapAndDrag`: Which touches and clicks pick a point.
- `String? emptyLabel`: What stands in the plot while there are no values; null, the reader's words for "no results".
- `ValueChanged<AntChartPointRef?>? onActivePointChanged`: Called with the picked point, or null when it is let go.
- `VoidCallback? onShowTable`: Shows the data as a table: offered to a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`AntButton`](icon-button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntBarChart(
            height: 180,
            categories: months,
            series: [
              AntChartSeries(
                label: 'Orders',
                points: [
                  for (final (i, y) in orders.indexed)
                    AntChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
