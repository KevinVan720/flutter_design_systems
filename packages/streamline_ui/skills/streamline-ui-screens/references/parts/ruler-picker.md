# Ruler picker: `StreamlineRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`StreamlineSlider`](slider.md) for a short range, or a rough value.
- [`StreamlineNumberField`](number-field.md) for a number people know and type.

## How it is made

`StreamlineRulerPicker(…)`

- `required double value`: The value under the needle.
- `required ValueChanged<double>? onChanged`: Called with each new value; null turns the ruler off.
- `double min = 0`: The least value.
- `double max = 100`: The greatest value.
- `double step = 1`: The values it settles on: every `step` from `min`.
- `int majorEvery = 10`: How many steps from one long, numbered mark to the next.
- `String Function(double, RawWidgetsLocalizations)? format`: How a value reads, on the scale, in the window and to a screen reader.
- `String? semanticLabel`: What a screen reader calls it.
- `ValueChanged<double>? onChangeStart`: Called as a drag or a key starts changing the value.
- `ValueChanged<double>? onChangeEnd`: Called once the value has settled.
- `FocusNode? focusNode`: The focus node.
- `bool autofocus = false`: Whether it takes the focus when first shown.

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
    child: StreamlineRulerPicker(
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
