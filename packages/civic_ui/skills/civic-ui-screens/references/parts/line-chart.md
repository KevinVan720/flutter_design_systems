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
