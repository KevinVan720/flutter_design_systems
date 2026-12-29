# Meter: `ComicMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`ComicLinearProgressIndicator`](linear-progress.md) for a task that comes to an end.
- [`ComicGauge`](gauge.md) for one reading shown large.

## How it is made

`ComicMeter(…)`

- `required Widget label`: Names the measured quantity.
- `required double value`: Current number of occupants.
- `double min = 0`: Scale start.
- `double max = 1`: The maximum value.
- `String? unit`: Optional unit suffix.
- `Widget? valueLabel`: The reading, in place of `value` and `unit` in the reader's digits: the value against its goal, say.

## Its pieces

`ComicShare(label, amount, …)`

- `String label`
- `num amount`: The amount represented by this entry.
- `String? figure`: The primary printed figure.
- `String? note`: Secondary explanatory text.
- `ComicShareFill? fill`: Its fill.

`ComicShares(…)`

- `required List<ComicShare> parts`: The parts represented by the chart.
- `double? total`: What the whole holds; null: the parts' sum.
- `String? freeLabel`: The name of what is free, as a last line of the key; null: it stays plain paper without a line.
- `String Function(double)? formatValue`: An amount in words, where a part gives no `ComicShare.figure`: '61.5 GB'.
- `ValueChanged<int?>? onActivePartChanged`: Called with the part a pointer, a finger or the arrow keys pick, the free part as the one after the last; null when none is.
- `String? semanticLabel`: What a screen reader calls it; null: the chart's own words.
- `String? stamp`: A word stamped over the bar's first part.
- `String? scaleStart`: The text under the bar's start, if it wants a scale.
- `String? scaleEnd`: The text under the bar's end, if it wants a scale.
- `String? scaleNote`: The text under the bar's middle, if it wants a scale.

Used with it: [`ComicButton`](button.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:comic_ui/comic_ui.dart';

class CheckCapacity extends StatefulWidget {
  const CheckCapacity({super.key});
  @override
  State<CheckCapacity> createState() => _CheckCapacityState();
}

class _CheckCapacityState extends State<CheckCapacity> {
  int people = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ComicMeter(
          label: Text('Room capacity'),
          value: people.toDouble(),
          max: 8,
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        ComicButton(
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
        ),
      ],
    ),
  );
}
```

## Show what uses the storage

A meter can show several parts, each in its own colour with its name below. Point at a part, tap it or use the arrow keys, and the line above gives its size.

```dart
import 'package:comic_ui/comic_ui.dart';

class SplitStorage extends StatefulWidget {
  const SplitStorage({super.key});
  @override
  State<SplitStorage> createState() => _SplitStorageState();
}

class _SplitStorageState extends State<SplitStorage> {
  static const parts = [
    ComicShare('Photos', 84),
    ComicShare('Videos', 62),
    ComicShare('Documents', 23),
  ];

  int? picked;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(switch (picked) {
          null => '169 of 256 GB used',
          final i when i < parts.length =>
            '${parts[i].label}: ${parts[i].amount} GB',
          _ => 'Free: 87 GB',
        }),
        const SizedBox(height: 12),
        ComicShares(
          parts: parts,
          semanticLabel: 'Storage',
          total: 256,
          freeLabel: 'Free',
          formatValue: (size) => '${size.round()} GB',
          onActivePartChanged: (i) => setState(() => picked = i),
        ),
      ],
    ),
  );
}
```
