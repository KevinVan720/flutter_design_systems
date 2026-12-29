# Sparkline: `PolariscopeSparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`PolariscopeLineChart`](line-chart.md) when people need to read the values.
- [`PolariscopeStat`](stat-tile.md) for the figure itself.

## How it is made

`PolariscopeSparkline(…)`

- `required List<double?> values`: The values, oldest first; null: a gap.
- `required String semanticLabel`: What the line shows, for a screen reader: say the trend.
- `Color? color`: The line's ink; null: the key ink.
- `double width = 96`: The line's width.
- `double height = 28`: The line's height.

Used with it: [`PolariscopeButton`](button.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeSparkline(
            width: 120,
            height: 32,
            values: requests,
            semanticLabel:
                '$period daily requests: '
                '${requests.map((v) => v.round()).join(', ')}',
          ),
          const SizedBox(height: 12),
          PolariscopeButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
          ),
        ],
      ),
    ),
  );
}
```
