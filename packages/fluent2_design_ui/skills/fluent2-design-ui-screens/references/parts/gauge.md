# Gauge: `Fluent2Gauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`Fluent2Spinner`](meter.md) for a small bar in a row or a card.
- [`Fluent2DialPicker`](dial-picker.md) for a value people set.
- [`Fluent2Spinner`](circular-progress.md) for a task that is running.

## How it is made

`Fluent2Gauge(…)`

- `required double value`: The reading, held between min and max: 72.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `double? low`: Values below this are low; null for no low part.
- `double? high`: Values above this are high; null for no high part.
- `double? optimum`: The best value, which decides whether the low, the middle or the high part is the good one.
- `String? label`: What it reads, under the reading: Storage. A screen reader hears it as the name.
- `RawChartValueFormat? valueFormat`: How the reading and the scale's ends are written: suffix ' GB'.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `String? semanticValue`: What a screen reader says instead of the number.
- `double size = 168`: The gauge's width. Drawn as Fluent's gauge chart and progress bar: a flat track in the neutral background and the fill over it, the reading in figures of one width.

Used with it: [`Fluent2Button`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});

  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  double _used = 72;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      Fluent2Gauge(
        value: _used,
        max: 100,
        // Fine below 60 GB, a warning to 85 GB, full above it.
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      Fluent2Button(
        onPressed: () => setState(() => _used = _used > 60 ? 52 : 72),
        child: Text(_used > 60 ? 'Free 20 GB' : 'Undo'),
      ),
    ],
  );
}
```
