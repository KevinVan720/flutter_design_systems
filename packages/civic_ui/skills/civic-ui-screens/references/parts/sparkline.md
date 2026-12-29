# Sparkline: `CivicSparkline`

A sparkline is a small line without axes that shows where a value is heading.

**Use it** beside a figure or a name.

**Use instead:**

- [`CivicLineChart`](line-chart.md) when people need to read the values.
- [`CivicKeyFigure`](stat-tile.md) for the figure itself.

## How it is made

`CivicSparkline(…)`

- `required String label`: Names the trend for a screen reader.
- `required List<double> values`: The values, in order.
- `String? valueLabel`: Says a value as text.
- `double width = 96`: The line’s width.
- `double height = 32`: The line’s height.

## Its pieces

`CivicSegment<T>(…)`

- `required T value`: What choosing it gives the group.
- `required String label`: Its text.
- `Widget? labelWidget`: What stands in place of `label`'s words (a label with a count, words in two styles); null shows `label`, which stays its name to a screen reader.
- `Widget? icon`: A glyph before the text.
- `bool enabled = true`: Whether it can be chosen.
- `String? semanticLabel`: What a screen reader says for it where its text says less ("Small" for "S"); null says `label`.

Used with it: [`CivicSegmentedControl`](segmented-control.md).

## Read a five-day trend

Compare two weeks of requests. The first ends at eight requests and the second ends at four. Read the Monday and Friday counts alongside the small line.

```dart
import 'package:civic_ui/civic_ui.dart';

class ReadDailyTrend extends StatefulWidget {
  const ReadDailyTrend({super.key});
  @override
  State<ReadDailyTrend> createState() => _ReadDailyTrendState();
}

class _ReadDailyTrendState extends State<ReadDailyTrend> {
  bool alternate = false;

  List<double> get requests =>
      alternate ? const [9, 8, 6, 7, 4] : const [3, 5, 4, 6, 8];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        CivicSegmentedControl<bool>(
          labelText: 'Show',
          segments: const [
            CivicSegment(value: false, label: 'First week'),
            CivicSegment(value: true, label: 'Second week'),
          ],
          value: alternate,
          onChanged: (next) => setState(() => alternate = next),
        ),
        CivicSparkline(label: 'Requests each day', values: requests),
        Text(
          'Monday ${requests.first.round()}, Friday ${requests.last.round()}',
        ),
      ],
    ),
  );
}
```
