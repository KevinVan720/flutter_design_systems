# Sparkline: `AntSparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`AntLineChart`](line-chart.md) when people need to read the values.
- [`AntStatistic`](stat-tile.md) for the figure itself.

## How it is made

`AntSparkline(…)`

- `required List<double> values`: The values, the oldest first.
- `String? semanticLabel`: What the line says, for a screen reader; null, nothing: where words beside it say it already.
- `double? width = 96`: How wide it is; null fills the room.
- `double height = 28`: How high it is.
- `bool filled = false`: Whether the field under the line is full.

Used with it: [`AntButton`](icon-button.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
            '$period · ${requests.first.toInt()} requests on Monday, '
            '${requests.last.toInt()} on Friday',
          ),
          const SizedBox(height: 8),
          AntSparkline(
            width: 120,
            height: 32,
            values: requests,
            semanticLabel:
                '$period daily requests: '
                '${requests.map((v) => v.round()).join(', ')}',
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
          ),
        ],
      ),
    ),
  );
}
```
