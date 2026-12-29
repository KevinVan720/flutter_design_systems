# Meter: `HologramMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`HologramProgress`](linear-progress.md) for a task that comes to an end.
- [`HologramGauge`](gauge.md) for one reading shown large.

## How it is made

`HologramMeter(…)`

- `required double value`: The reading.
- `double min = 0`: The least it can be.
- `double max = 1`: The most it can be.
- `double? low`: Under this the reading is low.
- `double? high`: Over this the reading is high.
- `double? optimum`: Where the reading is best; the middle of the range when null.
- `double height = 12`: Its height.
- `String? semanticLabel`: What a screen reader calls it.
- `String? semanticValue`: The reading's words for a screen reader; its percentage when null.

`HologramMeter.parts(…)`: A meter of several `parts` of one whole, like what fills a disk: each a plane of light in a colour of its own, side by side, and under them a line for each with its name and its value. Also takes `List<RawMeterPart> parts`, `double? total`, `String? freeLabel`, `String Function(double)? formatValue`, `bool legend = true`, `ValueChanged<int?>? onActivePartChanged`. Without `value`, `min`, `max`, `low`, `high`, `optimum`, `semanticValue`.

Used with it: [`HologramButton`](button.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        // A cell for each of the eight places.
        HologramMeter(
          value: people.toDouble(),
          max: 8,
          // Room to spare up to six places, crowded past it.
          high: 6,
          optimum: 0,
          semanticLabel: 'Room capacity',
          semanticValue: '$people of 8 places',
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        HologramButton(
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
import 'package:hologram_ui/hologram_ui.dart';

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
        Text(switch (picked) {
          null => '169 of 256 GB used',
          final i when i < parts.length =>
            '${parts[i].label}: ${parts[i].value.round()} GB',
          _ => 'Free: 87 GB',
        }),
        const SizedBox(height: 12),
        HologramMeter.parts(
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
