# Meter: `AntMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`AntProgress`](linear-progress.md) for a task that comes to an end.
- [`AntGauge`](gauge.md) for one reading shown large.

## How it is made

`AntMeter(parts, …)`

- `List<RawMeterPart> parts`: The parts, in order.
- `double? total`: The whole the `parts` are of; null, or less than they are together: their sum.
- `String? freeLabel`: What is left of `total`, in words ("Free"), which makes it a part to pick as the others; null: only the empty track.
- `String Function(double)? formatValue`: A part's value in words ("84.2 GB"); null: the reader's number alone.
- `bool legend = true`: Whether each part has a line under the bar with its name and its value.
- `ValueChanged<int?>? onActivePartChanged`: Hears the part picked, by its place in `parts`, or `parts`' length for what is free; null: none.
- `String? labelText`: Its name, over it.
- `double? thickness`: How thick the bar is; 8 when null, as an `AntProgress` is.
- `String? semanticLabel`: What a screen reader calls it, where no `labelText` shows a name.

## Its pieces

`AntProgressStatus`: `normal`, `active`, `success`, `exception`

Used with it: [`AntButton`](icon-button.md), [`AntProgress`](linear-progress.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        const Text('Room capacity'),
        const SizedBox(height: 4),
        AntProgress(
          value: people / 8,
          semanticLabel: 'Room capacity',
          status: people > 6 ? AntProgressStatus.exception : null,
          info: Text('$people of 8 places'),
        ),
        const SizedBox(height: 12),
        AntButton(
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
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntMeter(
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
