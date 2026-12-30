# Ruler picker: `CarbonRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`CarbonSlider`](slider.md) for a short range, or a rough value.
- [`CarbonNumberField`](number-field.md) for a number people know and type.

## How it is made

`CarbonRulerPicker(…)`

- `required double value`: The value under the mark.
- `required ValueChanged<double>? onChanged`: Called with each new value: a step crossed while the scale moves, a key, a screen reader's increase or decrease.
- `double min = 0`: The scale's least value.
- `double max = 100`: The scale's greatest value.
- `double step = 1`: The values it settles on: every `step` from `min`.
- `int majorEvery = 10`: How many steps from one labelled tick to the next: 10.
- `String Function(double, RawWidgetsLocalizations)? format`: How the value is written over the scale, under its long ticks and to a screen reader: '68 kg'.
- `String? semanticLabel`: What a screen reader calls the slider: Weight. Carbon has no ruler: the scale's hairline ticks slide in a field under a 2 px mark in the slider's ink.
- `ValueChanged<double>? onChangeStart`: A drag or a fling begun.
- `ValueChanged<double>? onChangeEnd`: A drag or a fling settled.
- `FocusNode? focusNode`
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
    child: CarbonRulerPicker(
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
