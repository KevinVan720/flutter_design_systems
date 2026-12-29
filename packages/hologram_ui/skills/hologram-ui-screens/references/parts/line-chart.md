# Line chart: `HologramLineChart`

A line chart shows how a value rises and falls over time.

**Use it** for many values in order, such as a balance each day.

**Use instead:**

- [`HologramBarChart`](bar-chart.md) for a few separate amounts.
- [`HologramAreaChart`](area-chart.md) for an amount that adds up.
- [`HologramSparkline`](sparkline.md) for the direction alone, beside a figure.

## How it is made

`HologramLineChart(…)`

- `required List<String> labels`: The labels along the foot, one for each value.
- `required List<HologramChartSeries> series`: The series, each a `HologramChartSeries`; with more than one, a legend stands under the plot.
- `required String semanticLabel`: What it shows, said first by a screen reader.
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

## Compare daily balances

Compare the balance over the first four days of January and February. January dips on day three, while February rises each day.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class CompareBalances extends StatefulWidget {
  const CompareBalances({super.key});

  @override
  State<CompareBalances> createState() => _CompareBalancesState();
}

class _CompareBalancesState extends State<CompareBalances> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get values =>
      alternate ? const [86, 92, 98, 112] : const [90, 100, 94, 106];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · daily balance'),
          const SizedBox(height: 12),
          HologramLineChart(
            height: 160,
            labels: const ['1', '2', '3', '4'],
            series: [HologramChartSeries('Balance', values)],
            semanticLabel: '$period daily balance',
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
