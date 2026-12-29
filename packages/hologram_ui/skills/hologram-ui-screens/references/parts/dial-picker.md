# Dial picker: `HologramDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`HologramSlider`](slider.md) where a flat, wide control fits better.
- [`HologramNumberField`](number-field.md) for a number people know and type.
- [`HologramGauge`](gauge.md) for a reading people can’t change.

## How it is made

`HologramDialPicker(…)`

- `required double value`: The picked value.
- `required ValueChanged<double>? onChanged`: Called with the value as it moves; null turns it off.
- `double min = 0`: The least value.
- `double max = 100`: The greatest value.
- `double step = 1`: The step it settles on.
- `int tickCount = 5`: How many ticks the arc carries.
- `double size = 160`: Its width and height at 100% text; it grows with the text.
- `String Function(double, RawWidgetsLocalizations)? format`: How a value is written; null: the locale's decimal.
- `String? semanticLabel`: What a screen reader calls it.
- `ValueChanged<double>? onChangeStart`: Called when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      HologramDialPicker(
        value: _degrees,
        min: 10,
        max: 30,
        step: 0.5,
        semanticLabel: 'Living room',
        format: (degrees, words) => '${words.formatDecimal(degrees)} °C',
        onChanged: (degrees) => setState(() => _degrees = degrees),
      ),
      const Text('Living room'),
    ],
  );
}
```
