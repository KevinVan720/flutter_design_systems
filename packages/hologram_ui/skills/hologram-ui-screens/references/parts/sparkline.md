# Sparkline: `HologramSparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`HologramLineChart`](line-chart.md) when people need to read the values.
- [`HologramStat`](stat-tile.md) for the figure itself.

## How it is made

`HologramSparkline(…)`

- `required List<double> values`: Its values, oldest first.
- `double width = 80`: Its width.
- `double height = 24`: Its height at the reader's usual text size; larger text grows it, as it grows the words beside it.
- `Color? color`: Its light; the theme's when null.
- `bool area = false`: Whether a plane of light fills under the line.
- `String? semanticLabel`: What a screen reader says for it; nothing when null.

Used with it: [`HologramButton`](button.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
          HologramSparkline(
            values: requests,
            width: 106,
            semanticLabel:
                '$period daily requests: ${requests.map((v) => v.round()).join(', ')}',
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
          ),
        ],
      ),
    ),
  );
}
```
