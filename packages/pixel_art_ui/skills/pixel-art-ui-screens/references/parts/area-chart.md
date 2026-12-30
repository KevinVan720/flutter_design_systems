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
- `String? semanticSummary`: What a screen reader reads about the data; null builds a sentence from it.
- `PixelChartInteraction interaction = PixelChartInteraction.tapAndDrag`: What a tap or a drag does; tapOnly leaves drags to a list that scrolls.
- `String? emptyLabel`: Shown when there are no values; "No results" in the app's language when null.
- `ValueChanged<PixelChartPoint?>? onActivePointChanged`: Called with the point picked, or null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`PixelChartSeries(label, values, …)`

- `String label`: The name, below the chart and beside a picked value.
- `List<double?> values`: The values, one for each label; null leaves a gap.
- `PixelRamp? ramp`: The colours; when null, the next ones of the theme.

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
