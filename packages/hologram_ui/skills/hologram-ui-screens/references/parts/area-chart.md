# Area chart: `HologramAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`HologramLineChart`](line-chart.md) for a value that rises and falls.
- [`HologramBarChart`](bar-chart.md) for separate amounts.

## How it is made

`HologramAreaChart(…)`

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

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});

  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get values =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · cumulative spending'),
          const SizedBox(height: 12),
          HologramAreaChart(
            height: 160,
            labels: const ['1', '2', '3', '4'],
            series: [HologramChartSeries('Spent', values)],
            semanticLabel: '$period cumulative spending',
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
