# Gauge: `HologramGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`HologramMeter`](meter.md) for a small bar in a row or a card.
- [`HologramDialPicker`](dial-picker.md) for a value people set.
- [`HologramSpinner`](circular-progress.md) for a task that is running.

## How it is made

`HologramGauge(…)`

- `required double value`: The reading.
- `double min = 0`: The least it can be.
- `double max = 1`: The most it can be.
- `double? low`: Below this the value is in the low band.
- `double? high`: Above this the value is in the high band.
- `double? optimum`: The best value: its band is the good one.
- `double size = 148`: Its width at the reader's usual text size; larger text grows it, as it grows the words in its middle.
- `double thickness = 10`: The arc's thickness.
- `String? label`: The words under its figure ("Focus").
- `HologramChartValueFormat? valueFormat`: How its value is written, with its unit.
- `String? semanticLabel`: What it measures, for a screen reader.
- `String? semanticValue`: Its value as said, in place of the written one.

Used with it: [`HologramButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramGauge(
        value: _used,
        max: 100,
        // Fine below 60 GB, a warning to 85 GB, full above it.
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        semanticLabel: 'Storage used',
        valueFormat: const HologramChartValueFormat(suffix: ' GB'),
      ),
      HologramButton(
        onPressed: () => setState(() => _used = _used > 60 ? 52 : 72),
        child: Text(_used > 60 ? 'Free 20 GB' : 'Undo'),
      ),
    ],
  );
}
```
