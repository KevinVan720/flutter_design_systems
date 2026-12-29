# Dial picker: `PolariscopeDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`PolariscopeSlider`](slider.md) where a flat, wide control fits better.
- [`PolariscopeNumberField`](number-field.md) for a number people know and type.
- [`PolariscopeGauge`](gauge.md) for a reading people can’t change.

## How it is made

`PolariscopeDialPicker(…)`

- `required double value`: The value the knob points to.
- `required ValueChanged<double>? onChanged`: Called with each new value; null disables it.
- `double min = 0`: The lowest value.
- `double max = 100`: The highest value.
- `double step = 1`: How far a key steps it.
- `int tickCount = 5`: How many numbered marks the arc carries.
- `double size = 180`: The dial's width and height.
- `String Function(double, RawWidgetsLocalizations)? format`: How a value reads, in the middle and to a screen reader.
- `String? semanticLabel`: What a screen reader calls it.
- `ValueChanged<double>? onChangeStart`: Called when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => PolariscopeDialPicker(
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
