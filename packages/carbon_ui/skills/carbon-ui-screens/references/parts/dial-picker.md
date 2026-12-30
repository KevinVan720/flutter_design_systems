# Dial picker: `CarbonDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`CarbonSlider`](slider.md) where a flat, wide control fits better.
- [`CarbonNumberField`](number-field.md) for a number people know and type.
- [`CarbonGauge`](gauge.md) for a reading people can’t change.

## How it is made

`CarbonDialPicker(…)`

- `required double value`: The value the thumb points at.
- `required ValueChanged<double>? onChanged`: Called with each new value.
- `double min = 0`: The scale's least value, at the arc's start.
- `double max = 100`: The scale's greatest value, at the arc's end.
- `double step = 1`: The values it settles on: every `step` from `min`.
- `double? pageStep`: Page Up and Page Down's change; null: a tenth of the range.
- `String Function(double, RawWidgetsLocalizations)? format`: How the value is written in the middle, at the arc's ends and to a screen reader: '21.5 °C'.
- `String? label`: What it sets, under the value: Living room. A screen reader hears it as the name unless semanticLabel is given.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `double size = 200`: The dial's width and height. Carbon's slider bent round an arc: a 4 px track, the stretch to the value in the slider's ink, its round thumb.
- `ValueChanged<double>? onChangeStart`: A press or a drag begun.
- `ValueChanged<double>? onChangeEnd`: A press or a drag let go.
- `FocusNode? focusNode`
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => CarbonDialPicker(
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
