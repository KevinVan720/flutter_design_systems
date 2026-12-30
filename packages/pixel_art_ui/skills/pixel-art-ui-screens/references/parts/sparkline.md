# Sparkline: `PixelSparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`PixelLineChart`](line-chart.md) when people need to read the values.
- [`PixelStat`](stat-tile.md) for the figure itself.

## How it is made

`PixelSparkline(…)`

- `required List<double> values`: The values, with the oldest first.
- `int width = 40`: The width in art pixels.
- `int height = 12`: The height in art pixels.
- `String? semanticLabel`: The name for a screen reader; null when a text beside it says the same.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          const PixelGapY(6),
          PixelSparkline(
            width: 53,
            values: requests,
            semanticLabel:
                '$period daily requests: ${requests.map((v) => v.round()).join(', ')}',
          ),
          const PixelGapY(6),
          PixelButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
          ),
        ],
      ),
    ),
  );
}
```
