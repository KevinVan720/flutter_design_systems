# Gauge: `BacklitGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`BacklitMeter`](meter.md) for a small bar in a row or a card.
- [`BacklitDialPicker`](dial-picker.md) for a value people set.
- [`BacklitSpinner`](circular-progress.md) for a task that is running.

## How it is made

`BacklitGauge(…)`

- `required double value`: The reading.
- `double min = 0`: The scale's low end.
- `double max = 1`: The scale's high end.
- `double? low`: Below it, the reading is low.
- `double? high`: Above it, the reading is high.
- `double? optimum`: The best reading, which decides which zone is good: the fill turns success, warning or danger.
- `Widget? label`: Words under the reading.
- `double size = 168`: The dial's diameter.
- `BacklitChartValueFormat? valueFormat`: How the reading is written; null: a whole percentage of the scale.
- `String? semanticLabel`: What is measured, for a screen reader.
- `String? semanticValue`: How a screen reader says the reading.

Used with it: [`BacklitButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const BacklitChartValueFormat(suffix: ' GB'),
      ),
      BacklitButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}
```
