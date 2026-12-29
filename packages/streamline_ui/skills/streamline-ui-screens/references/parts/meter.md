# Meter: `StreamlineMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`StreamlineProgressBar`](linear-progress.md) for a task that comes to an end.
- [`StreamlineGauge`](gauge.md) for one reading shown large.

## How it is made

`StreamlineMeter(…)`

- `required double value`: The measure: how far the glass is lit along the slot.
- `double min = 0`: The slot's empty end.
- `double max = 1`: The slot's full end.
- `double? low`: Below it, the measure is low.
- `double? high`: Above it, the measure is high.
- `double? optimum`: The best measure, which decides which range is good: jade glass there, amber in the fair range, red in the bad.
- `String? semanticLabel`: What is measured, for a screen reader.
- `String? semanticValue`: How a screen reader says the measure.

`StreamlineMeter.parts(…)`: A meter of several `parts` of one whole, like what fills a disk: panes of coloured glass side by side in the slot, and under it a line for each with its name and its value. Also takes `List<RawMeterPart> parts`, `double? total`, `String? freeLabel`, `String Function(double)? formatValue`, `bool legend = true`, `ValueChanged<int?>? onActivePartChanged`. Without `value`, `min`, `max`, `low`, `high`, `optimum`, `semanticValue`.

Used with it: [`StreamlineButton`](button.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineMeter(
          value: people / 8,
          high: 0.8,
          semanticLabel: 'Room capacity',
          semanticValue: '$people of 8 places',
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        StreamlineButton(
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
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineMeter.parts(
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
