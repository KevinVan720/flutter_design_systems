# Area chart: `PixelAreaChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`PixelLineChart`](line-chart.md) for a value that rises and falls.
- [`PixelBarChart`](bar-chart.md) for separate amounts.

## How it is made

`PixelAreaChart(…)`

- `required List<String> labels`: The labels along the foot, one per value.
- `required List<PixelChartSeries> series`: The series: each a name and its values, a null value a gap.
- `required String semanticLabel`: What it shows, for a screen reader.
- `int height = 80`: Its height in art pixels, the labels included.
- `PixelChartValueFormat? valueFormat`: Writes the values with their unit.
- `String? semanticSummary`: The data in a sentence for a screen reader, in place of its own.
- `PixelChartInteraction interaction = PixelChartInteraction.tapAndDrag`: What a tap or a drag does; tapOnly leaves drags to a list that scrolls.
- `String? emptyLabel`: What the plot says with nothing to show; "No results" in the reader's language when null.
- `ValueChanged<PixelChartPoint?>? onActivePointChanged`: Called with the point picked, or null.
- `FocusNode? focusNode`: Its focus, to move it from outside.
- `bool autofocus = false`: Whether it takes the focus when it first shows.

## Its pieces

`PixelChartSeries(label, values, …)`

- `String label`: Its name, in the legend and the readout.
- `List<double?> values`: Its values, in the labels' order; null, a gap.
- `PixelRamp? ramp`: Its colour; the theme's series colours in turn when null.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});

  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double> get totals =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$period · cumulative spending'),
          const PixelGapY(6),
          PixelAreaChart(
            height: 80,
            labels: const ['1', '2', '3', '4'],
            series: [PixelChartSeries('Spent', totals)],
            semanticLabel: '$period cumulative spending',
          ),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
