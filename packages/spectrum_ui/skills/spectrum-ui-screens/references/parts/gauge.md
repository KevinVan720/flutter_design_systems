# Gauge: `SpectrumGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`SpectrumMeter`](meter.md) for a small bar in a row or a card.
- [`SpectrumDialPicker`](dial-picker.md) for a value people set.
- [`SpectrumProgressCircle`](circular-progress.md) for a task that is running.

## How it is made

`SpectrumGauge(…)`

- `required double value`: The current reading.
- `double min = 0`: The low end of the scale.
- `double max = 1`: The high end of the scale.
- `double? low`: Readings below this count as low.
- `double? high`: Readings above this count as high.
- `double? optimum`: The best reading. Further from it the arc turns amber, then red.
- `Widget? label`: The text under the reading.
- `double size = 168`: The diameter of the gauge.
- `SpectrumChartValueFormat? valueFormat`: How the reading is written. By default as a percentage.
- `String? semanticLabel`: The name for a screen reader.
- `String? semanticValue`: What a screen reader says for the value; the shown value when null.

Used with it: [`SpectrumButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const SpectrumChartValueFormat(suffix: ' GB'),
      ),
      SpectrumButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}
```
