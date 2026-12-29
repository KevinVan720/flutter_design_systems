# Meter: `SpectrumMeter`

A meter shows how much of a limited amount is in use.

**Use it** for storage, seats or another amount with a limit.

**Use instead:**

- [`SpectrumProgressBar`](linear-progress.md) for a task that comes to an end.
- [`SpectrumGauge`](gauge.md) for one reading shown large.

## How it is made

`SpectrumMeter(…)`

- `required double value`: The current amount.
- `double min = 0`: The low end of the scale.
- `double max = 1`: The high end of the scale.
- `double? low`: Amounts below this count as low.
- `double? high`: Amounts above this count as high.
- `double? optimum`: The best amount. Further from it the bar turns amber, then red.
- `String? labelText`: What is measured, above the bar.
- `String? valueText`: The amount in words, at the end of the line above the bar.
- `SpectrumTone tone = SpectrumTone.informative`: The colour of the bar where `low`, `high` and `optimum` do not set it.
- `SpectrumSize size = SpectrumSize.m`: How thick the bar and how large the words are.
- `SpectrumStaticColor? staticColor`: Its colour on a picture or a coloured ground.
- `String? semanticLabel`: What is measured, for a screen reader.

`SpectrumMeter.parts(…)`: A meter of several `parts` of one whole, like what fills a disk: each in a colour of its own, side by side, and under them a line for each with its name and its value. Also takes `List<RawMeterPart> parts`, `double? total`, `String? freeLabel`, `String Function(double)? formatValue`, `bool legend = true`, `ValueChanged<int?>? onActivePartChanged`. Without `value`, `min`, `max`, `low`, `high`, `optimum`, `valueText`, `tone`, `staticColor`.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

`SpectrumStaticColor`: `white`, `black`

`SpectrumTone`: `neutral`, `informative`, `positive`, `notice`, `negative`

Used with it: [`SpectrumButton`](button.md).

## Check room capacity

The room holds eight people. Add two at a time and watch the level and count change. Reset the room when all eight places are taken.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumMeter(
          value: people / 8,
          high: 0.8,
          labelText: 'Room capacity',
          valueText: '$people of 8 places',
        ),
        const SizedBox(height: 12),
        SpectrumButton(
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
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumMeter.parts(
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
