# Area chart: `CivicAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`CivicLineChart`](line-chart.md) for a value that rises and falls.
- [`CivicBarChart`](bar-chart.md) for separate amounts.

## How it is made

`CivicAreaChart(…)`

- `required Widget title`: Names the chart, as its heading and its table’s caption.
- `required List<String> labels`: The point names along the foot, in order.
- `required List<CivicChartSeries> series`: Each line’s name and its values; a null value is a gap.
- `Widget? summary`: What the chart shows, as text, above it.
- `String Function(double)? valueLabel`: A value in words; null: the reader's numbers.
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

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:civic_ui/civic_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});
  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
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
          CivicAreaChart(
            height: 180,
            title: Text(
              'Spending so far, ${alternate ? 'February' : 'January'}',
            ),
            labelHeader: 'Day',
            labels: const ['Day 1', 'Day 2', 'Day 3', 'Day 4'],
            series: [
              CivicChartSeries(
                'Total',
                alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
