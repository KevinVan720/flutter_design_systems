# Bar chart: `WeBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`WeLineChart`](line-chart.md) for many values over time.
- [`WeDonutChart`](pie-chart.md) for the parts of a whole.
- [`WeHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`WeBarChart(…)`

- `required List<RawChartSeries> series`: The series: each a `WeChartSeries` with a label and its points.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `required List<String> categories`: The names along the x axis, one per point.
- `bool horizontal = false`: Whether the categories run down and their amounts across: for long names, or many of them.
- `double? limit`: What is over this value is red: a budget, a goal not to pass.
- `double? height`: The chart's height.
- `WeChartValueFormat? valueFormat`: How a value is written on the axis and in the readout.
- `WeChartPointRef? highlighted`: The column that stands out while none is picked, such as today.
- `String? semanticSummary`: What a screen reader hears of the data; null: a sentence built from it.
- `WeChartInteraction interaction = WeChartInteraction.tapAndDrag`: What touches and clicks do: `WeChartInteraction.tapOnly` leaves drags to a list that scrolls.
- `String? emptyLabel`: What stands in the chart while there is no data.
- `ValueChanged<WeChartPointRef?>? onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the data as a table.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`WeButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          WeBarChart(
            height: 180,
            categories: months,
            series: [
              WeChartSeries(
                label: 'Orders',
                points: [
                  for (final (i, y) in orders.indexed)
                    WeChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
