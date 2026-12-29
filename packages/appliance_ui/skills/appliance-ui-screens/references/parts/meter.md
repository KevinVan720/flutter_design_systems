# Meter: `ApplianceMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`ApplianceProgressBar`](linear-progress.md) for a task that comes to an end.
- [`ApplianceGauge`](gauge.md) for one reading shown large.

## How it is made

`ApplianceMeter(…)`

- `required double value`: Occupied fraction between zero and one.
- `required Widget label`: Names the measured quantity.
- `String? valueText`: The reading in words ("6.2 of 10 GB"); the percentage otherwise.
- `double high = 0.85`: Sets the threshold for a high reading.
- `double width = 160`: The window's width.
- `Axis direction = Axis.vertical`: How the window and its words stand: `Axis.vertical`, the legend and the figure centred under the window, as a gauge on a panel is printed; `Axis.horizontal`, the two beside the window at its reading end, from its start.

`ApplianceMeter.parts(…)`: A meter of several `parts`: a display with a bar for each, as long as its share, and under it each one's name and amount. Also takes `List<RawMeterPart> parts`, `double? total`, `String? freeLabel`, `String Function(double)? formatValue`, `bool legend = true`, `ValueChanged<int?>? onActivePartChanged`. Without `value`, `high`, `width`, `direction`.

Used with it: [`ApplianceButton`](button.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceMeter(
          value: people / 8,
          label: Text('Room capacity'),
          width: 120,
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        ApplianceButton(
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
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceMeter.parts(
          parts,
          label: Text('Storage'),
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
