# Gauge: `PolariscopeGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`PolariscopeMeter`](meter.md) for a small bar in a row or a card.
- [`PolariscopeDialPicker`](dial-picker.md) for a value people set.
- [`PolariscopeSpinner`](circular-progress.md) for a task that is running.

## How it is made

`PolariscopeGauge(…)`

- `required double value`: The reading.
- `double min = 0`: The scale's low end.
- `double max = 1`: The scale's high end.
- `double? low`: Below it, the reading is low.
- `double? high`: Above it, the reading is high.
- `double? optimum`: The best reading, which decides which zone is good: the fill turns success, warning or danger.
- `Widget? label`: Words under the reading.
- `double size = 180`: The dial's diameter.
- `String? semanticLabel`: The name for a screen reader.
- `String? semanticValue`: The value for a screen reader; null reads what is shown.
- `PolariscopeChartValueFormat? valueFormat`: How the reading is written; null: a whole percentage of the scale.

Used with it: [`PolariscopeButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const PolariscopeChartValueFormat(suffix: ' GB'),
      ),
      PolariscopeButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}
```
