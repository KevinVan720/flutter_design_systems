# Meter: `PixelMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`PixelProgressBar`](linear-progress.md) for a task that comes to an end.
- [`PixelGauge`](gauge.md) for one reading shown large.

## How it is made

`PixelMeter(…)`

- `required double value`: How full, from min to max (0 to 1 by default).
- `double min = 0`: The least it can be.
- `double max = 1`: The most it can be.
- `double? low`: Under this the bar warns; never when null.
- `double? high`: Past this the bar turns to the danger colour; never when null.
- `double? optimum`: Where the reading is best: it decides which side of low and high is good.
- `String? semanticLabel`: What it measures, for a screen reader.
- `String? semanticValue`: The reading as words.

`PixelMeter.parts(…)`: A meter of several `parts` of one whole, like what fills a disk: the track's blocks lit in each part's colour, and under it a line for each with its name and its value. Also takes `List<RawMeterPart> parts`, `double? total`, `String? freeLabel`, `String Function(double)? formatValue`, `bool legend = true`, `ValueChanged<int?>? onActivePartChanged`. Without `value`, `min`, `max`, `low`, `high`, `optimum`, `semanticValue`.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelMeter(
          value: people / 8,
          high: 0.8,
          semanticLabel: 'Room capacity',
          semanticValue: '$people of 8 places',
        ),
        const PixelGapY(6),
        Text('Using $people of 8 places'),
        const PixelGapY(6),
        PixelButton(
          onPressed: () =>
              setState(() => people = people == 8 ? 2 : people + 2),
          child: Text(people == 8 ? 'Reset room' : 'Add two people'),
        ),
      ],
    ),
  );
}
```

## Show what uses the storage

A meter can show several parts, each in its own colour with its name below. Point at a part, tap it or use the arrow keys, and the line above gives its size.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class SplitStorage extends StatefulWidget {
  const SplitStorage({super.key});
  @override
  State<SplitStorage> createState() => _SplitStorageState();
}

class _SplitStorageState extends State<SplitStorage> {
  static const parts = [
    RawMeterPart('Photos', 84),
    RawMeterPart('Videos', 62),
    RawMeterPart('Documents', 23),
  ];

  int? picked;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelText(switch (picked) {
          null => '169 of 256 GB used',
          final i when i < parts.length =>
            '${parts[i].label}: ${parts[i].value.round()} GB',
          _ => 'Free: 87 GB',
        }),
        const PixelGapY(6),
        PixelMeter.parts(
          parts,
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
