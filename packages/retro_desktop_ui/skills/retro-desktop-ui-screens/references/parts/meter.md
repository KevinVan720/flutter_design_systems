# Meter: `RetroDesktopMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`RetroDesktopLinearProgressIndicator`](linear-progress.md) for a task that comes to an end.
- [`RetroDesktopGauge`](gauge.md) for one reading shown large.

## How it is made

`RetroDesktopMeter(…)`

- `required Widget label`: Names the measured quantity.
- `required double value`: Current number of occupants.
- `double min = 0`: The lower bound of the supported range.
- `double max = 1`: The maximum value.

`RetroDesktopMeter.parts(…)`: A meter of several `parts`: bars one after the other in a trough, each in a colour and a hatch of its own, and under it each one's name and amount. Also takes `List<RawMeterPart> parts`, `double? total`, `String? freeLabel`, `String Function(double)? formatValue`, `bool legend = true`, `ValueChanged<int?>? onActivePartChanged`, `Widget? valueText`. Without `value`, `min`, `max`.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopMeter(
            label: Text('Room capacity'),
            value: people.toDouble(),
            max: 8,
          ),
          const SizedBox(height: 12),
          Text('Using $people of 8 places'),
          const SizedBox(height: 12),
          RetroDesktopButton(
            Text(people == 8 ? 'Reset room' : 'Add two people'),
            onPressed: () =>
                setState(() => people = people == 8 ? 2 : people + 2),
          ),
        ],
      ),
    ),
  );
}
```

## Show what uses the storage

A meter can show several parts, each in its own colour with its name below. Point at a part, tap it or use the arrow keys, and the line above gives its size.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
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
          RetroDesktopMeter.parts(
            parts,
            label: Text('Storage'),
            total: 256,
            freeLabel: 'Free',
            formatValue: (size) => '${size.round()} GB',
            onActivePartChanged: (i) => setState(() => picked = i),
          ),
        ],
      ),
    ),
  );
}
```
