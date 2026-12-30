# Gauge: `RetroDesktopGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`RetroDesktopMeter`](meter.md) for a small bar in a row or a card.
- [`RetroDesktopDialPicker`](dial-picker.md) for a value people set.
- [`RetroDesktopCircularProgressIndicator`](circular-progress.md) for a task that is running.

## How it is made

`RetroDesktopGauge(…)`

- `required double value`: The reading, held between min and max.
- `double min = 0`: The scale's least value.
- `double max = 1`: The scale's greatest value.
- `double? low`: Where the low part of the scale ends.
- `double? high`: Where the high part of the scale starts.
- `double? optimum`: The best reading, which says which part of the scale is good.
- `String? label`: What it measures; also its screen reader name.
- `RawChartValueFormat? valueFormat`: Writes the reading and the scale's ends with their unit; null, a percentage.
- `int tickCount = 5`: About how many ticks the scale has.
- `double size = 160`: The dial's width.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `String? semanticValue`: What a screen reader hears as the reading; null, the reading as `valueFormat` writes it.

Used with it: [`RetroDesktopButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class CheckStorage extends StatefulWidget {
  const CheckStorage({super.key});

  @override
  State<CheckStorage> createState() => _CheckStorageState();
}

class _CheckStorageState extends State<CheckStorage> {
  // Gigabytes in use, of 100: fine below 60, a warning to 85, full past it.
  double used = 72;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      RetroDesktopGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: 'Storage',
        valueFormat: const RawChartValueFormat(suffix: ' GB'),
      ),
      RetroDesktopButton(
        const Text('Free 20 GB'),
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
      ),
    ],
  );
}
```
