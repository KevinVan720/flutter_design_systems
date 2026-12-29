# Gauge: `NeumorphicGauge`

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [`NeumorphicMeter`](meter.md) for a small bar in a row or a card.
- [`NeumorphicKnob`](dial-picker.md) for a value people set.
- [`NeumorphicCircularProgressIndicator`](circular-progress.md) for a task that is running.

## How it is made

`NeumorphicGauge(…)`

- `FocusNode? focusNode`: An optional focus node for the control; it uses its own when null.
- `bool autofocus = false`: Whether the control takes focus when it first appears.
- `required double value`: The reading, between min and max.
- `double min = 0`: The lower bound of the gauge scale.
- `double max = 100`: The scale's greatest value.
- `double? now`: An optional reference marker on the gauge scale.
- `required String figure`: The reading as written in the middle ("72 GB").
- `required String name`: What it measures; a screen reader hears it as the name.
- `String? note`: A line under the figure ("Running low"), heard after the figure.
- `Widget? noteIcon`: The glyph displayed beside the supporting note.
- `bool live = false`: Whether to emphasize the active state with the pigment colour.
- `VoidCallback? onPressed`: Called when the item is activated.

Used with it: [`NeumorphicButton`](button.md).

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicGauge(
        value: used,
        max: 100,
        figure: '${used.round()} GB',
        name: 'Storage',
        note: used > 85
            ? 'Full'
            : used > 60
            ? 'Running low'
            : null,
      ),
      NeumorphicButton(
        onPressed: used > 60 ? () => setState(() => used -= 20) : null,
        child: const Text('Free 20 GB'),
      ),
    ],
  );
}
```
