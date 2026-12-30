# Dial picker: `RetroDesktopDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`RetroDesktopSlider`](slider.md) where a flat, wide control fits better.
- [`RetroDesktopNumberField`](number-field.md) for a number people know and type.
- [`RetroDesktopGauge`](gauge.md) for a reading people can’t change.

## How it is made

`RetroDesktopDialPicker(…)`

- `required double value`: The number.
- `required ValueChanged<double>? onChanged`: Called with each step it is turned to; null disables it.
- `double min = 0`: The least number.
- `double max = 100`: The greatest number.
- `double step = 1`: How much a step is.
- `double? pageStep`: How much Page Up and Page Down change it; null is a tenth of the scale.
- `String? label`: The label below the number.
- `RawChartValueFormat? valueFormat`: How the numbers are written, such as with a unit; null writes the number.
- `int tickCount = 5`: How many marks have a number.
- `double size = 180`: Its width and height.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `ValueChanged<double>? onChangeStart`: Called with the number when somebody starts to turn it.
- `ValueChanged<double>? onChangeEnd`: Called with the number when it stops.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`RetroDesktopSurface`](page.md).

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopDialPicker(
      value: celsius,
      min: 10,
      max: 30,
      step: .5,
      label: 'Thermostat',
      valueFormat: const RawChartValueFormat(suffix: ' °C', fractionDigits: 1),
      onChanged: (next) => setState(() => celsius = next),
    ),
  );
}
```
