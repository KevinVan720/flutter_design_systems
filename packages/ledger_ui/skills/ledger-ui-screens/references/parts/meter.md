# Meter: `LedgerGauge`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`LedgerProgressBar`](linear-progress.md) for a task that comes to an end.

## How it is made

`LedgerGauge(…)`

- `required double ratio`: Occupied places as a fraction of capacity.
- `double? pace`: The share of the month gone, its line on the gauge.
- `double budgetAt = 1`: Where the budget stands along the gauge, a share of its width.
- `bool tick = true`: Whether the budget's tick stands across the gauge.
- `LedgerGaugeTone tone = LedgerGaugeTone.ink`: How the part spent or saved is coloured.
- `Widget? paceLabel`: Text over the pace's line (Today).
- `Widget? startLabel`: Text at the empty end of the gauge.
- `Widget? endLabel`: Text at the full end.
- `Widget? budgetLabel`: Text under the budget's tick.
- `String? semanticLabel`: Names the reading.

## Its pieces

`LedgerGaugeTone`: `ink`, `accent`

`LedgerStackBar(…)`

- `required List<LedgerStackPart> parts`: The parts, in order: all of them named, or none.
- `double? total`: What the whole bar holds; null: the parts together.
- `String? freeLabel`: What is left of `total`, in words ("Free"), which makes it a part to pick as the others; null: only the empty place.
- `String Function(double)? formatValue`: A named part's value in words ("84.2 GB"); null: the number.
- `bool legend = true`: Whether named parts stand in a key under the bar.
- `ValueChanged<int?>? onActivePartChanged`: Hears the part picked, by its place in `parts`, or `parts`' length for what is free; null: none.
- `String? semanticLabel`: What a screen reader says the bar is.

`LedgerStackPart(value, tone)`

- `double value`: What the part holds; the parts share the bar by it.
- `LedgerStackTone tone`: How the part is hatched; null: the next hatch, by its place.

`LedgerStackPart.named(…)`: A part called `label` worth `value`, for a bar with a key under it. Also takes `String label`, `String? valueText`, `Color? color`.

Used with it: [`LedgerButton`](button.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerGauge(
          ratio: people / 8,
          semanticLabel: 'Room capacity',
          startLabel: Text('0'),
          endLabel: Text('8'),
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        LedgerButton(
          Text(people == 8 ? 'Reset room' : 'Add two people'),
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
import 'package:ledger_ui/ledger_ui.dart';

class SplitStorage extends StatefulWidget {
  const SplitStorage({super.key});
  @override
  State<SplitStorage> createState() => _SplitStorageState();
}

class _SplitStorageState extends State<SplitStorage> {
  static const parts = [
    LedgerStackPart.named('Photos', 84),
    LedgerStackPart.named('Videos', 62),
    LedgerStackPart.named('Documents', 23),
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
        LedgerStackBar(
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
