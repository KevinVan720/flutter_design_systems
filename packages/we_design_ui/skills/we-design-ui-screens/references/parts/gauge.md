# Gauge: `WeGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`WeMeter`](meter.md) for a small bar in a row or a card.
- [`WeDialPicker`](dial-picker.md) for a value people set.
- [`WeSpinner`](circular-progress.md) for a task that is running.

## How it is made

`WeGauge(…)`

- `required double value`: The reading.
- `double min = 0`: The least of the scale.
- `double max = 1`: The most of the scale.
- `double? low`: Under this the reading is low.
- `double? high`: Over this the reading is high.
- `double? optimum`: The best reading: it says which end of the scale is the good one.
- `Widget? label`: What stands under the reading.
- `double size = 168`: How wide it is.
- `WeChartValueFormat? valueFormat`: How the reading is written; null, as a share of the scale.
- `String? semanticLabel`: Its name for a screen reader.
- `String? semanticValue`: The reading for a screen reader, where the words on it are not enough.

`WeGauge.dial(…)`: A whole ring that is green up to `value`, round `child`: a timer that runs, the hours of a day. Also takes `Widget? child`. Without `low`, `high`, `optimum`, `label`, `valueFormat`.

Used with it: [`WeButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeGauge(
        value: used,
        max: 100,
        low: 60,
        high: 85,
        optimum: 0,
        label: const Text('Storage'),
        semanticLabel: 'Storage',
        valueFormat: const WeChartValueFormat(suffix: ' GB'),
      ),
      WeButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}
```
