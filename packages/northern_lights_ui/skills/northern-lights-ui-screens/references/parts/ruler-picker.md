# Ruler picker: `AuroraRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`AuroraSlider`](slider.md) for a short range, or a rough value.
- [`AuroraNumberField`](number-field.md) for a number people know and type.

## How it is made

`AuroraRulerPicker(…)`

- `required double value`: The current value.
- `required ValueChanged<double>? onChanged`: Called with the new value as the ruler moves. Null disables it.
- `double min = 0`: The lowest value.
- `double max = 100`: The highest value.
- `double step = 1`: The value between two marks.
- `int majorEvery = 10`: How many marks there are from one numbered mark to the next.
- `String Function(double, RawWidgetsLocalizations)? format`: How the value is written above the ruler and read by a screen reader.
- `String? semanticLabel`: The name of the ruler, for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.
- `FocusNode? focusNode`: The focus node of the ruler.
- `bool autofocus = false`: Whether it takes the focus when the page opens.

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class SetWeight extends StatefulWidget {
  const SetWeight({super.key});

  @override
  State<SetWeight> createState() => _SetWeightState();
}

class _SetWeightState extends State<SetWeight> {
  double kilograms = 68;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: AuroraRulerPicker(
      value: kilograms,
      min: 30,
      max: 150,
      semanticLabel: 'Weight',
      format: (kg, words) => '${words.formatDecimal(kg)} kg',
      onChanged: (next) => setState(() => kilograms = next),
    ),
  );
}
```
