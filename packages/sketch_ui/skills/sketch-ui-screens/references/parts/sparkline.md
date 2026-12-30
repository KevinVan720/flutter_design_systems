# Sparkline: `SketchSparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`SketchLineChart`](line-chart.md) when people need to read the values.
- [`SketchStat`](stat-tile.md) for the figure itself.

## How it is made

`SketchSparkline(…)`

- `required List<double> values`: The values, oldest first.
- `required String semanticLabel`: The name for a screen reader.
- `double? width`: The width; null fills the width, or is 160 in a `Row`, which sets no limit.
- `double height = 40`: Its height.
- `String Function(double)? formatValue`: Writes a value for a screen reader; null reads the number in the user's language.

Used with it: [`SketchButton`](button.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
            child: SketchSparkline(
              values: requests,
              semanticLabel:
                  '$period daily requests: ${requests.map((v) => v.round()).join(', ')}',
            ),
          ),
          const SizedBox(height: 12),
          SketchButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
          ),
        ],
      ),
    ),
  );
}
```
