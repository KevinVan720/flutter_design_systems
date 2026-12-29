# Bar chart: `HologramBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`HologramLineChart`](line-chart.md) for many values over time.
- [`HologramDonutChart`](pie-chart.md) for the parts of a whole.
- [`HologramHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`HologramBarChart(…)`

- `required List<String> labels`: The labels along the foot, one for each value.
- `required List<HologramChartSeries> series`: The series, each a `HologramChartSeries`; with more than one, a legend stands under the plot.
- `required String semanticLabel`: What it shows, said first by a screen reader.
- `bool horizontal = false`: Whether the bars lie as rows, the values running across from the reading start: for long names, or many of them.
- `double height = 200`: Its height, the labels included.
- `HologramChartValueFormat? valueFormat`: How its values are written, with their unit; the reader's numbers alone when null.
- `String? semanticSummary`: The data in a sentence for a screen reader, in place of its own.
- `HologramChartInteraction interaction = HologramChartInteraction.tapAndDrag`: What touches and clicks do: `HologramChartInteraction.tapOnly` in a list that scrolls, `HologramChartInteraction.hoverOnly` on a card that opens.
- `String? emptyLabel`: What the plot says with nothing to show; "No results" in the reader's language when null.
- `ValueChanged<HologramChartPoint?>? onActivePointChanged`: Called when the picked point changes.
- `FocusNode? focusNode`: Its focus, to move it from outside.
- `bool autofocus = false`: Whether it takes the focus when it first shows.

## Its pieces

`HologramChartSeries(label, values, …)`

- `String label`: Its name, in the legend and the readout.
- `List<double?> values`: Its values, in the labels' order; null, a gap.
- `Color? color`: Its light; the theme's series colours in turn when null.

Used with it: [`HologramButton`](button.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});

  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
  bool alternate = false;

  String get period => alternate ? 'Q2' : 'Q1';

  List<double> get values =>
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
          HologramBarChart(
            height: 160,
            labels: months,
            series: [HologramChartSeries('Orders', values)],
            semanticLabel: '$period monthly orders',
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
