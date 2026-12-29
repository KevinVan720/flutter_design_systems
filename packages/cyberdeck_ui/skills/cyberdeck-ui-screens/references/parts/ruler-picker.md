# Ruler picker: `CyberdeckRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`CyberdeckSlider`](slider.md) for a short range, or a rough value.
- [`CyberdeckNumberField`](number-field.md) for a number people know and type.

## How it is made

`CyberdeckRulerPicker(…)`

- `required double value`: The value, between `min` and `max`.
- `required ValueChanged<double>? onChanged`: Called with each new value; null turns the ruler off.
- `double min = 0`: The scale's lowest value.
- `double max = 100`: The scale's highest value.
- `double step = 1`: The scale's step: a tick each, and what a drag settles on.
- `int majorEvery = 10`: How many steps from one labelled tick to the next: 10.
- `String Function(double, RawWidgetsLocalizations)? format`: How the value is written over the scale, under its long ticks and to a screen reader: '68 kg'.
- `String? semanticLabel`: What a screen reader calls the slider: Weight. A cut well holds the scale's vernier ticks and mono figures under a needle in the fill ink, capped with the slider's diamond; focus sets the pips at the well's corners.
- `ValueChanged<double>? onChangeStart`: Called when a drag or a key starts to change the value.
- `ValueChanged<double>? onChangeEnd`: Called when the value settles.
- `FocusNode? focusNode`: The ruler's focus node; null: its own.
- `bool autofocus = false`: Whether it takes the focus when it first shows.

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
    child: CyberdeckRulerPicker(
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
