# Bar chart: `ExpressiveBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`ExpressiveLineChart`](line-chart.md) for many values over time.
- [`ExpressivePieChart`](pie-chart.md) for the parts of a whole.
- [`ExpressiveHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`ExpressiveBarChart(…)`

- `required List<ExpressiveChartPoint> points`: Labelled values in display order.
- `int? highlight`: The bar drawn in `primary` (today), if any.
- `double aspectRatio = 2`: Controls the width relative to the plot height.
- `String? semanticLabel`: Overrides the spoken description that the chart builds from its labelled values.
- `ExpressiveChartTarget? target`: A goal's dotted line.
- `bool loading = false`: Whether the plot is a skeleton while the data loads.
- `bool tooltip = false`: Whether a pointer shows the bar under it.
- `RawChartInteraction? interaction`: How a touch and a click reach the chart; null picks for where it stands (`ExpressiveChart.interaction`).
- `bool showTableToggle = false`: Whether a "Show data table" disclosure under the chart opens its values as a table for anyone.
- `String? labelHeader`: The table's first column heading (what the rows are: "Month"); none when null.

## Its pieces

`ExpressiveChartPoint(label, value, …)`

- `String label`: The axis label.
- `double value`: The value (≥ 0 on a zero domain).
- `double? at`: Where the point stands on the x axis, in the unit of the chart's `span` (days from the range's start, say: a reading at 8 PM stands at 8 PM of its day); by its index when null.
- `Color? color`: The point's own colour on a line (the status its value is in: a score under its goal in an amber, a pulse in its zone's colour), drawing its dot and the segment that ends at it; the series' colour when null.

`ExpressiveChartTarget(value, …)`

- `double value`: Where the goal stands.
- `required String label`: What it is called: `Goal`.

Used with it: [`ExpressiveFilledButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          const SizedBox(height: 12),
          ExpressiveBarChart(
            points: [
              for (var i = 0; i < orders.length; i++)
                ExpressiveChartPoint(months[i], orders[i]),
            ],
          ),
          const SizedBox(height: 12),
          ExpressiveFilledButton(
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
