# Line chart: `CivicLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`CivicBarChart`](bar-chart.md) for a few separate amounts.
- [`CivicAreaChart`](area-chart.md) for an amount that adds up.
- [`CivicSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`CivicLineChart(…)`

- `required Widget title`: Names the chart, as its heading and its table’s caption.
- `required List<String> labels`: The point names along the foot, in order.
- `required List<CivicChartSeries> series`: Each line’s name and its values; a null value is a gap.
- `Widget? summary`: What the chart shows, as text, above it.
- `String Function(double)? valueLabel`: A value in words ("€1,240"); null: the reader's numbers.
- `String? labelHeader`: Names the table’s first column.
- `String? missingLabel`: Says a missing value in the table and the card.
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

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:civic_ui/civic_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});
  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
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
              CivicSegment(value: false, label: 'January'),
              CivicSegment(value: true, label: 'February'),
            ],
            value: alternate,
            onChanged: (next) => setState(() => alternate = next),
          ),
          CivicLineChart(
            height: 180,
            title: Text('Daily balance, ${alternate ? 'February' : 'January'}'),
            labelHeader: 'Day',
            labels: const ['Day 1', 'Day 2', 'Day 3', 'Day 4'],
            series: [
              CivicChartSeries(
                'Total',
                alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
