# Dial picker: `WeDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`WeSlider`](slider.md) where a flat, wide control fits better.
- [`WeNumberField`](number-field.md) for a number people know and type.
- [`WeGauge`](gauge.md) for a reading people can’t change.

## How it is made

`WeDialPicker(…)`

- `required double value`: The number it is turned to.
- `required ValueChanged<double>? onChanged`: Called with each number it is turned to; null turns it off.
- `double min = 0`: The least number.
- `double max = 100`: The greatest number.
- `double step = 1`: The number from one stop to the next.
- `int tickCount = 5`: How many small marks stand inside the ring.
- `double size = 220`: How wide it is.
- `String Function(double, RawWidgetsLocalizations)? format`: The words of a number, such as "21.5°".
- `String? semanticLabel`: Its name for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called as a drag begins.
- `ValueChanged<double>? onChangeEnd`: Called as a drag ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => WeDialPicker(
    value: celsius,
    min: 10,
    max: 30,
    step: 0.5,
    size: 240,
    semanticLabel: 'Thermostat',
    format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
    onChanged: (next) => setState(() => celsius = next),
  );
}
```
