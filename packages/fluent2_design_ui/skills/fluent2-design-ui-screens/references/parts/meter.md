# Meter: `Fluent2Spinner`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`Fluent2ProgressBar`](linear-progress.md) for a task that comes to an end.
- [`Fluent2Gauge`](gauge.md) for one reading shown large.

## How it is made

`Fluent2Spinner(…)`

- `Fluent2SpinnerSize size = Fluent2SpinnerSize.medium`: Fluent's `size`: how large it turns.
- `Widget? label`: The text next to the ring; when null, a screen reader says "Loading" in the app's language.
- `bool below = true`: Whether the label is below the ring; false puts it after the ring.
- `bool inverted = false`: Whether it is on the brand colour, which makes it light.
- `double? value`: How far it is, from 0 to 1; null lets it turn.

## Its pieces

`Fluent2SegmentBar(…)`

- `required List<Fluent2SegmentBarPart> segments`: The segments, in order.
- `double? total`: The whole; the sum of the segments when null.
- `double thickness = 8`: The thickness of the bar.
- `bool legend = true`: Whether there is a legend below the bar.
- `String? freeLabel`: A name for what is left of `total`, such as "Free", to show it in the legend.
- `String Function(double)? formatValue`: Writes a value as text, such as "84.2 GB", for segments without a `Fluent2SegmentBarPart.valueText`.
- `ValueChanged<int?>? onActivePartChanged`: Called with the index of the picked segment, or null for none.
- `String? semanticLabel`: The name for a screen reader.

`Fluent2SegmentBarPart(label, value, …)`

- `String label`: The name, shown in the legend.
- `double value`: How large the segment is, in the same unit as the others.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `String? valueText`: The value as text in the legend, such as "3.1 GB".
- `Fluent2ChartHue? hue`: The colour; the next colour of the charts when null.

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
