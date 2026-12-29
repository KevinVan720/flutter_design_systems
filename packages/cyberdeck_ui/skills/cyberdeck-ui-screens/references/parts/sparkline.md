# Sparkline: `CyberdeckSparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`CyberdeckLineChart`](line-chart.md) when people need to read the values.
- [`CyberdeckStat`](stat-tile.md) for the figure itself.

## How it is made

`CyberdeckSparkline(…)`

- `required List<double> values`: Sequential numeric values.
- `required String semanticLabel`: Screen-reader summary label.
- `double width = 120`: Width in logical pixels.
- `double height = 36`: Height in logical pixels.
- `Color? color`: Optional stroke color override.
- `RawChartInteraction interaction = RawChartInteraction.tapAndDrag`: What reads a point out: a tap or a drag along it, the default; on a card that is a button, `RawChartInteraction.hoverOnly`, so a tap is the card's.

Used with it: [`CyberdeckButton`](button.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
            child: CyberdeckSparkline(
              values: requests,
              semanticLabel:
                  '$period daily requests: ${requests.map((v) => v.round()).join(', ')}',
            ),
          ),
          const SizedBox(height: 12),
          CyberdeckButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
          ),
        ],
      ),
    ),
  );
}
```
