# Bar chart: `BacklitBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`BacklitLineChart`](line-chart.md) for many values over time.
- [`BacklitDonutChart`](pie-chart.md) for the parts of a whole.
- [`BacklitHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`BacklitBarChart(…)`

- `required List<RawChartSeries> series`: The series: each a `BacklitChartSeries` with a label and its points.
- `required String semanticLabel`: What the chart shows, for a screen reader.
- `required List<String> categories`: The names along the x axis, one per point.
- `bool horizontal = false`: Whether the bars lie on their side: for long names, or many of them.
- `double? height`: The chart's height.
- `BacklitChartValueFormat? valueFormat`: How a value is written on the axis and in the readout.
- `BacklitChartPointRef? highlighted`: The column that stands out while none is picked, such as today.
- `String? semanticSummary`: What a screen reader hears of the data; null, a sentence made from it.
- `BacklitChartInteraction interaction = BacklitChartInteraction.tapAndDrag`: Which touches and clicks pick a point.
- `String? emptyLabel`: What stands in the chart while there is no data.
- `ValueChanged<BacklitChartPointRef?>? onActivePointChanged`: Receives the picked point as a pointer or the arrow keys move.
- `VoidCallback? onShowTable`: Shows the data as a table: offered to a screen reader.
- `FocusNode? focusNode`: Its focus; null, its own.
- `bool autofocus = false`: Whether it takes the focus when it first shows.

Used with it: [`BacklitButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitBarChart(
            height: 180,
            categories: months,
            series: [
              BacklitChartSeries(
                label: 'Orders',
                points: [
                  for (final (i, y) in orders.indexed)
                    BacklitChartPoint(i.toDouble(), y),
                ],
              ),
            ],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          BacklitButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
