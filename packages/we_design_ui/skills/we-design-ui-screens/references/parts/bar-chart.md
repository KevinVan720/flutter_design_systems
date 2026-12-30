# Bar chart: `WeBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`WeLineChart`](line-chart.md) for many values over time.
- [`WeDonutChart`](pie-chart.md) for the parts of a whole.
- [`WeHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`WeBarChart(…)`

- `required List<RawChartSeries> series`: The series.
- `required String semanticLabel`: The name for a screen reader.
- `required List<String> categories`: The categories below the chart.
- `bool horizontal = false`: Whether the bars are horizontal.
- `double? limit`: A limit, such as a budget.
- `double? height`: The height without the legend; when null, 200, or as much as the rows of a horizontal bar chart need.
- `WeChartValueFormat? valueFormat`: How values are written; as plain numbers when null.
- `WeChartPointRef? highlighted`: The point that is highlighted while none is picked, such as the one of today.
- `String? semanticSummary`: A sentence about the values, for a screen reader; when null, one is made from them.
- `WeChartInteraction interaction = WeChartInteraction.tapAndDrag`: Which gestures pick a point.
- `String? emptyLabel`: The text when there are no values; "No results" in the app's language when null.
- `ValueChanged<WeChartPointRef?>? onActivePointChanged`: Called with the picked point, and with null when none is picked.
- `VoidCallback? onShowTable`: Called when a screen reader asks for the values as a table; null doesn't offer it.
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
