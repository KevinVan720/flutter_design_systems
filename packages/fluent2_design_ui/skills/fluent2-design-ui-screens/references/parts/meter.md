# Meter: `Fluent2Spinner`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`Fluent2ProgressBar`](linear-progress.md) for a task that comes to an end.
- [`Fluent2Gauge`](gauge.md) for one reading shown large.

## How it is made

`Fluent2Spinner(…)`

- `Fluent2SpinnerSize size = Fluent2SpinnerSize.medium`: Fluent's `size`: how large it turns.
- `Widget? label`: Names the quantity being measured.
- `bool below = true`: Places the label beside or below the ring.
- `bool inverted = false`: Drawn on a brand fill.
- `double? value`: The current value, as a fraction of the maximum.

## Its pieces

`Fluent2SegmentBar(…)`

- `required List<Fluent2SegmentBarPart> segments`: The parts, in order.
- `double? total`: The whole; null is the parts' sum.
- `double thickness = 8`: The bar's thickness.
- `bool legend = true`: Draw the key under the bar.
- `String? freeLabel`: What is left of `total`, in words ("Free"), which makes it a part to pick as the others; null: only the empty track.
- `String Function(double)? formatValue`: A value in words ("84.2 GB"), where a part has no `Fluent2SegmentBarPart.valueText` of its own; null: the number.
- `ValueChanged<int?>? onActivePartChanged`: Hears the part picked, by its place in `segments`, or `segments`' length for what is free; null: none.
- `String? semanticLabel`: What the bar measures ("Storage, 6.2 GB of 10 GB").

`Fluent2SegmentBarPart(label, value, …)`

- `String label`: The part's name, in the legend.
- `double value`: How much of the whole the part is.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place in the legend; `label` still names it (for a screen reader).
- `String? valueText`: The value's words in the legend; null prints `value`.
- `Fluent2ChartHue? hue`: The part's colour; null takes the next chart hue.

`Fluent2SpinnerSize`: `extraTiny`, `tiny`, `extraSmall`, `small`, `medium`, `large`, `extraLarge`, `huge`

Used with it: [`Fluent2Button`](button.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Spinner(
          label: Text('Room capacity'),
          value: people / 8,
          below: false,
        ),
        const SizedBox(height: 12),
        Text('Using $people of 8 places'),
        const SizedBox(height: 12),
        Fluent2Button(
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
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SplitStorage extends StatefulWidget {
  const SplitStorage({super.key});
  @override
  State<SplitStorage> createState() => _SplitStorageState();
}

class _SplitStorageState extends State<SplitStorage> {
  static const parts = [
    Fluent2SegmentBarPart('Photos', 84),
    Fluent2SegmentBarPart('Videos', 62),
    Fluent2SegmentBarPart('Documents', 23),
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
        Fluent2SegmentBar(
          segments: parts,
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
