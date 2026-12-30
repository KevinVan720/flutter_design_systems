# Gauge: `HologramGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`HologramMeter`](meter.md) for a small bar in a row or a card.
- [`HologramDialPicker`](dial-picker.md) for a value people set.
- [`HologramSpinner`](circular-progress.md) for a task that is running.

## How it is made

`HologramGauge(…)`

- `required double value`: The value.
- `double min = 0`: The smallest value.
- `double max = 1`: The largest value.
- `double? low`: Values below this are low.
- `double? high`: Values above this are high.
- `double? optimum`: The best value.
- `double size = 148`: The width with a normal text size.
- `double thickness = 10`: The width of the arc.
- `String? label`: The text below the number, such as "Focus".
- `HologramChartValueFormat? valueFormat`: How the value is written.
- `String? semanticLabel`: The name for a screen reader.
- `String? semanticValue`: What a screen reader says for the value; null uses the one that is shown.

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
