# Sparkline: `NeumorphicSparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`NeumorphicLineChart`](line-chart.md) when people need to read the values.
- [`NeumorphicStatTile`](stat-tile.md) for the figure itself.

## How it is made

`NeumorphicSparkline(…)`

- `required String semanticLabel`: Names the series and period.
- `required List<double?> values`: Daily counts in chronological order.
- `String? summary`: A sentence on what the data shows, for a screen reader; null reads the values.
- `double width = 96`: Sets the width of the small plot.
- `double height = 32`: Sets the height of the small plot.
- `String Function(double)? format`: Writes a value for a screen reader; null reads the number in the user's language.

Used with it: [`NeumorphicButton`](button.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
            child: NeumorphicSparkline(
              values: requests,
              semanticLabel: '$period daily requests',
            ),
          ),
          const SizedBox(height: 12),
          NeumorphicButton(
            child: Text(alternate ? 'Show Week 1' : 'Show Week 2'),
            onPressed: () => setState(() => alternate = !alternate),
          ),
        ],
      ),
    ),
  );
}
```
