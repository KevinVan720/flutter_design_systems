# Bar chart: `PixelBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`PixelLineChart`](line-chart.md) for many values over time.
- [`PixelDonutChart`](pie-chart.md) for the parts of a whole.
- [`PixelHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`PixelBarChart(…)`

- `required List<String> labels`: The labels along the foot, one per bar group.
- `required List<PixelChartSeries> series`: The series: each a name and its values, a null value a gap.
- `required String semanticLabel`: What it shows, for a screen reader.
- `bool horizontal = false`: Whether the bars run as rows, their names at the start.
- `int height = 80`: Its height in art pixels, the labels included.
- `PixelChartValueFormat? valueFormat`: Writes the values with their unit.
- `String? semanticSummary`: The data in a sentence for a screen reader, in place of its own.
- `PixelChartInteraction interaction = PixelChartInteraction.tapAndDrag`: What a tap or a drag does; tapOnly leaves drags to a list that scrolls.
- `String? emptyLabel`: What the plot says with nothing to show; "No results" in the reader's language when null.
- `ValueChanged<PixelChartPoint?>? onActivePointChanged`: Called with the point picked, or null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`PixelChartSeries(label, values, …)`

- `String label`: Its name, in the legend and the readout.
- `List<double?> values`: Its values, in the labels' order; null, a gap.
- `PixelRamp? ramp`: Its colour; the theme's series colours in turn when null.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          const PixelGapY(6),
          PixelBarChart(
            height: 80,
            labels: months,
            series: [PixelChartSeries('Orders', orders)],
            semanticLabel: '$period monthly orders',
          ),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Q1' : 'Show Q2'),
          ),
        ],
      ),
    ),
  );
}
```
