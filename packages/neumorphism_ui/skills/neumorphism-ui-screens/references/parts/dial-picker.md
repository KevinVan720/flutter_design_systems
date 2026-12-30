# Dial picker: `NeumorphicKnob`

A dial picker sets a number by turning a knob, as on a thermostat.

**Use it** where people know the value from a real dial, such as the temperature of a room.

**Use instead:**

- [`NeumorphicSlider`](slider.md) where a flat, wide control fits better.
- [`NeumorphicNumberField`](number-field.md) for a number people know and type.
- [`NeumorphicGauge`](gauge.md) for a reading people can’t change.

## How it is made

`NeumorphicKnob(…)`

- `required double value`: Where the knob points, 0 to 1: here 10 to 30 °C mapped onto it.
- `ValueChanged<double>? onChanged`: Called as a press, a drag or a key turns it.
- `int? divisions`: The stops it snaps to: 40, half a degree each.
- `String? semanticLabel`: Its name for a screen reader: Thermostat.
- `String Function(double)? semanticFormatter`: How a screen reader hears the value: 21.0 °C.
- `ValueChanged<double>? onChangeStart`: Called with the value when a drag or a key begins to turn it.
- `ValueChanged<double>? onChangeEnd`: Called with the value when a drag or a key has turned it.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Set the thermostat

The thermostat is at 21 °C. Press anywhere on the dial, or drag round it, to point it at a new temperature; it snaps to half a degree.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class SetTemperature extends StatefulWidget {
  const SetTemperature({super.key});

  @override
  State<SetTemperature> createState() => _SetTemperatureState();
}

class _SetTemperatureState extends State<SetTemperature> {
  double celsius = 21;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      NeumorphicKnob(
        // The knob turns through 0 to 1: 10 to 30 °C in half degrees.
        value: (celsius - 10) / 20,
        divisions: 40,
        semanticLabel: 'Thermostat',
        semanticFormatter: (turn) =>
            '${(10 + turn * 20).toStringAsFixed(1)} °C',
        onChanged: (turn) => setState(() => celsius = 10 + turn * 20),
      ),
      Text('Thermostat ${celsius.toStringAsFixed(1)} °C'),
    ],
  );
}
```
