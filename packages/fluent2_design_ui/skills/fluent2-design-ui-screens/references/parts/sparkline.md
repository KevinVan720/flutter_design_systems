# Sparkline: `Fluent2Sparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`Fluent2LineChart`](line-chart.md) when people need to read the values.
- [`Fluent2Stat`](stat-tile.md) for the figure itself.

## How it is made

`Fluent2Sparkline(…)`

- `required List<double> values`: Daily counts in chronological order.
- `Fluent2ChartHue hue = Fluent2ChartHue.brand`: The colour.
- `bool area = false`: Whether the area below the line is coloured too.
- `double height = 32`: Sets the height of the small plot.
- `double? width`: Sets the width of the small plot.
- `Color? background`: The background it is on, for the ring around the last point; the surface colour when null.
- `String? semanticLabel`: Names the series and period.

## Its pieces

`Fluent2ChartHue`: `brand`, `cornflower`, `pumpkin`, `magenta`, `forest`, `lavender`, `neutral`

Used with it: [`Fluent2Button`](button.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadDailyTrend extends StatefulWidget {
  const ReadDailyTrend({super.key});
  @override
  State<ReadDailyTrend> createState() => _ReadDailyTrendState();
}

class _ReadDailyTrendState extends State<ReadDailyTrend> {
  bool alternate = false;

  String get period => alternate ? 'Week 2' : 'Week 1';

  List<double> get requests =>
      alternate ? const [9, 8, 6, 7, 4] : const [3, 5, 4, 6, 8];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$period · ${requests.first.toInt()} requests on Monday, ${requests.last.toInt()} on Friday',
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 106,
            child: Fluent2Sparkline(
              values: requests,
              semanticLabel: '$period daily requests',
            ),
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
          ),
        ],
      ),
    ),
  );
}
```
