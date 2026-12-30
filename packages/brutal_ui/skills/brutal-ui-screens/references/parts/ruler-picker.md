# Ruler picker: `BrutalRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`BrutalSlider`](slider.md) for a short range, or a rough value.
- [`BrutalStepper`](number-field.md) for a number people know and type.

## How it is made

`BrutalRulerPicker(…)`

- `required double value`: The value, from `min` to `max`.
- `required ValueChanged<double>? onChanged`: Called with each new value; null disables the ruler.
- `double min = 0`: The least value.
- `double max = 100`: The greatest value.
- `double step = 1`: The value of a tick, and the step of dragging and the arrow keys.
- `int majorEvery = 10`: How many steps from one labelled tick to the next: 10.
- `String Function(double, RawWidgetsLocalizations)? format`: How the value is written over the scale, under its long ticks and to a screen reader: '68 kg'.
- `String? semanticLabel`: What a screen reader calls the slider: Weight. Brutalism has no ruler: the scale slides in a ruled field under a block in the signal colour, the value in the headline's figures over it.
- `ValueChanged<double>? onChangeStart`: Called when the user starts to change the value.
- `ValueChanged<double>? onChangeEnd`: Called when the user has finished changing the value.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class SetWeight extends StatefulWidget {
  const SetWeight({super.key});

  @override
  State<SetWeight> createState() => _SetWeightState();
}

class _SetWeightState extends State<SetWeight> {
  double _kg = 68;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: BrutalRulerPicker(
      value: _kg,
      min: 30,
      max: 200,
      semanticLabel: 'Weight',
      format: (kg, words) => '${words.formatDecimal(kg)} kg',
      onChanged: (kg) => setState(() => _kg = kg),
    ),
  );
}
```
