# Dial picker: `ClayDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`ClaySlider`](slider.md) where a flat, wide control fits better.
- [`ClayNumberField`](number-field.md) for a number people know and type.
- [`ClayGauge`](gauge.md) for a reading people can’t change.

## How it is made

`ClayDialPicker(…)`

- `required double value`: The value it points to.
- `required ValueChanged<double>? onChanged`: Called with each new value; null disables it.
- `double min = 0`: The smallest value.
- `double max = 100`: The largest value.
- `double step = 1`: The distance between two values it can have, from `min` on.
- `double? pageStep`: Page Up and Page Down's change; null: a tenth of the range.
- `String Function(double, RawWidgetsLocalizations)? format`: How the value is written in the middle, at the arc's ends and to a screen reader: '21.5 °C'.
- `String? label`: What it sets, under the value: Living room. A screen reader hears it as the name unless semanticLabel is given.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `double size = 200`: The dial's width and height. A groove pressed into the clay, the coral coil in it, the slider's white ball at its end.
- `ValueChanged<double>? onChangeStart`: Called when a press or a drag begins to change the value.
- `ValueChanged<double>? onChangeEnd`: Called when a press or a drag has changed the value.
- `FocusNode? focusNode`
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:clay_ui/clay_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => ClayDialPicker(
    value: _degrees,
    min: 10,
    max: 30,
    step: 0.5,
    label: 'Living room',
    format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
    onChanged: (degrees) => setState(() => _degrees = degrees),
  );
}
```
