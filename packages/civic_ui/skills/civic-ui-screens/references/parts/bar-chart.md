# Bar chart: `CivicBarChart`

A bar chart compares amounts by the length of their bars.

**Use it** for a few separate amounts, such as the orders of each month.

**Use instead:**

- [`CivicLineChart`](line-chart.md) for many values over time.
- [`CivicPieChart`](pie-chart.md) for the parts of a whole.
- [`CivicHeatmap`](heatmap.md) for amounts in rows and columns.

## How it is made

`CivicBarChart(…)`

- `required Widget title`: Names the chart, as its heading and its table’s caption.
- `required List<String> labels`: The bar names along the foot, in order.
- `required List<CivicChartSeries> series`: Each set of bars’ name and its values; a null value is said as missing.
- `Widget? summary`: What the chart shows, as text, above it.
- `String Function(double)? valueLabel`: A value in words; null: the reader's numbers.
- `String? labelHeader`: Names the table’s first column.
- `String? missingLabel`: Says a missing value in the table and over its place.
- `double height = 240`: The chart's height at the reader's text size of 1.
- `FocusNode? focusNode`

## Its pieces

`CivicChartSeries(label, values)`

- `String label`: Its name, in the legend, the table and what a screen reader hears.
- `List<double?> values`: Its values, in the order of the chart's labels.

`CivicSegment<T>(…)`

- `required T value`: What choosing it gives the group.
- `required String label`: Its text.
- `Widget? labelWidget`: What stands in place of `label`'s words (a label with a count, words in two styles); null shows `label`, which stays its name to a screen reader.
- `Widget? icon`: A glyph before the text.
- `bool enabled = true`: Whether it can be chosen.
- `String? semanticLabel`: What a screen reader says for it where its text says less ("Small" for "S"); null says `label`.

Used with it: [`CivicSegmentedControl`](segmented-control.md).

## Compare monthly orders

Compare orders in the first and second quarters. The second month has the most orders in the first quarter and the fewest in the second.

```dart
import 'package:civic_ui/civic_ui.dart';

class CompareQuarters extends StatefulWidget {
  const CompareQuarters({super.key});
  @override
  State<CompareQuarters> createState() => _CompareQuartersState();
}

class _CompareQuartersState extends State<CompareQuarters> {
  bool alternate = false;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          CivicSegmentedControl<bool>(
            labelText: 'Show',
            segments: const [
              CivicSegment(value: false, label: 'First quarter'),
              CivicSegment(value: true, label: 'Second quarter'),
            ],
            value: alternate,
            onChanged: (next) => setState(() => alternate = next),
          ),
          CivicBarChart(
            height: 140,
            title: Text('Orders, ${alternate ? 'second' : 'first'} quarter'),
            labelHeader: 'Month',
            labels: alternate
                ? const ['Apr', 'May', 'Jun']
                : const ['Jan', 'Feb', 'Mar'],
            series: [
              CivicChartSeries(
                'Orders',
                alternate ? const [18, 10, 24] : const [12, 20, 16],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
