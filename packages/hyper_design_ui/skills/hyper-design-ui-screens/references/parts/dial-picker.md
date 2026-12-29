# Dial picker: `HyperDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`HyperSlider`](slider.md) where a flat, wide control fits better.
- [`HyperNumberField`](number-field.md) for a number people know and type.
- [`HyperGauge`](gauge.md) for a reading people can’t change.

## How it is made

`HyperDialPicker(…)`

- `required double value`: The current value.
- `required ValueChanged<double>? onChanged`: Called with the new value as the knob moves. Null disables the dial.
- `double min = 0`: The lowest value.
- `double max = 100`: The highest value.
- `double step = 1`: How far one press of an arrow key moves the value.
- `int tickCount = 5`: How many numbers show along the arc. One that would touch the value is left out.
- `double size = 180`: The width and height of the dial.
- `String Function(double, RawWidgetsLocalizations)? format`: How the value is written in the middle and read by a screen reader.
- `String? semanticLabel`: The name of the dial, for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.
- `FocusNode? focusNode`: The focus node of the dial.
- `bool autofocus = false`: Whether it takes the focus when the page opens.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => HyperDialPicker(
    value: celsius,
    min: 10,
    max: 30,
    step: .5,
    semanticLabel: 'Thermostat',
    format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
    onChanged: (next) => setState(() => celsius = next),
  );
}
```
