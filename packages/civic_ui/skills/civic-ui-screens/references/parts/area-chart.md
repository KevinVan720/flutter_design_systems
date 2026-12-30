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
- `String Function(double)? valueLabel`: Writes a value, such as "€1,240"; a number in the app's language when null.
- `String? labelHeader`: Names the table’s first column.
- `String? missingLabel`: Says a missing value in the table and the card.
- `double height = 240`: The height, with the labels but without the title and the legend.
- `FocusNode? focusNode`

## Its pieces

`CivicChartSeries(label, values)`

- `String label`: The name, for the legend, the table and a screen reader.
- `List<double?> values`: The values, in the order of the chart's labels.

`CivicSegment<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be selected.
- `String? semanticLabel`: The name for a screen reader; `label` when null.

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
