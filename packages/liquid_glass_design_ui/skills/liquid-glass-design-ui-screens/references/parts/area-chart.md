# Area chart: `GlassLineChart`

An area chart is a line chart with the space below the line filled.

**Use it** for an amount that adds up over time, such as spending.

**Use instead:**

- [`GlassBarChart`](bar-chart.md) for separate amounts.

## How it is made

`GlassLineChart(…)`

- `required String semanticLabel`: What the chart shows ("Sales by month"), said first by a screen reader.
- `required List<GlassChartSeries> series`: The values.
- `List<String>? categories`: The categories along x, one value each; null: the series' x, numbers.
- `bool showArea = false`: Whether the area under the line is filled, as AreaMark fills it.
- `bool showSymbols = false`: Whether each value is marked, each series with its own symbol.
- `bool includesZero = true`: Whether the value axis reaches 0.
- `RawChartValueFormat? valueFormat`: How the values are written; null: as the user's language writes numbers.
- `RawChartFormat? formatX`: How x's numbers are written; null: the reader's numbers, or the categories.
- `ValueChanged<int?>? onSelected`: Called with the value picked (its place in its series), or null when the pick goes.
- `GlassChartCalloutBuilder? calloutBuilder`: What the callout over a picked value shows; null: a `GlassChartCallout` of its x and value.
- `bool enabled = true`: Whether a finger, a mouse or the keyboard picks a value.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassChartCallout(…)`

- `required String title`: What was picked ("Wed").
- `required String value`: Its value ("6,100 steps").
- `Brightness? brightness`: Light or dark; null follows the platform.

`GlassChartSeries(…)`

- `required String label`: Its name ("Steps"), in the legend and said by a screen reader.
- `required List<double?> values`: Its values in order; null leaves a gap.
- `List<double>? x`: Where each value stands along x, for a chart of numbers; null: on the chart's categories, or 0, 1, 2 … in order.
- `Color? color`: Its colour; null: the next of the system's (blue, green, orange, purple, red).

Used with it: [`GlassButton`](icon-button.md).

## Track cumulative spending

Switch months to compare spending over the first four days. The total reaches 80 in January and 96 in February.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});

  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double?> get totals =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text('$period · cumulative spending'),
          ),
          // Room for the callout over a picked value, 10 above the plot.
          const Padding(
            padding: EdgeInsets.only(top: 4, bottom: 10),
            child: Opacity(
              opacity: 0,
              child: GlassChartCallout(title: '', value: ''),
            ),
          ),
          SizedBox(
            height: 160,
            child: GlassLineChart(
              showArea: true,
              categories: const ['1', '2', '3', '4'],
              series: [GlassChartSeries(label: 'Spent', values: totals)],
              semanticLabel: '$period cumulative spending',
            ),
          ),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
```
