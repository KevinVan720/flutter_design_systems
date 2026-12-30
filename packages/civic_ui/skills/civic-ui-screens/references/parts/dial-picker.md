# Dial picker: `CivicDialPicker`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`CivicSlider`](slider.md) where a flat, wide control fits better.
- [`CivicNumberField`](number-field.md) for a number people know and type.
- [`CivicGauge`](gauge.md) for a reading people can’t change.

## How it is made

`CivicDialPicker(…)`

- `required double value`: The value, between `min` and `max`.
- `required ValueChanged<double>? onChanged`: Called with the new value while it changes; null disables it.
- `double min = 0`: The lowest value.
- `double max = 100`: The highest value.
- `double step = 1`: How much one step changes the value.
- `double? pageStep`: Page Up and Page Down's change; null: a tenth of the range.
- `String Function(double, RawWidgetsLocalizations)? format`: How the value is written in the middle, at the arc's ends and to a screen reader: '21.5 °C'.
- `String? label`: What it sets, under the value: Living room. A screen reader hears it as the name unless semanticLabel is given.
- `String? semanticLabel`: The name for a screen reader; `label` when null.
- `double size = 220`: The dial's width and height. The slider bent round an arc: its well-edged track, the action-coloured fill to the value and its thumb standing across the track.
- `ValueChanged<double>? onChangeStart`: Called with the value when the user starts to change it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the user is done.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:civic_ui/civic_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double _degrees = 21;

  @override
  Widget build(BuildContext context) => CivicDialPicker(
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
