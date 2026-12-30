# Sparkline: `MinimalSparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`MinimalLineChart`](line-chart.md) when people need to read the values.
- [`MinimalStat`](stat-tile.md) for the figure itself.

## How it is made

`MinimalSparkline(data, …)`

- `List<double> data`: The values, oldest first.
- `double? height`: Its height; null uses the style's size, or 40.
- `Color? color`: Its colour; null uses the style's `foregroundColor`, or the text colour.
- `bool area = true`: Whether the area under the line has a light tint.
- `bool endDot = true`: Whether the last value has a dot.
- `String? semanticLabel`: The name for a screen reader; null hides it from one.

Used with it: [`MinimalButton`](button.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
            child: MinimalSparkline(
              requests,
              semanticLabel:
                  '$period daily requests: ${requests.map((v) => v.round()).join(', ')}',
            ),
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
