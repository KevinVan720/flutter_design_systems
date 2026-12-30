# Ruler picker: `RetroDesktopRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`RetroDesktopSlider`](slider.md) for a short range, or a rough value.
- [`RetroDesktopNumberField`](number-field.md) for a number people know and type.

## How it is made

`RetroDesktopRulerPicker(…)`

- `required double value`: The weight: 68.
- `required ValueChanged<double>? onChanged`: Called as the scale moves, with each step it reaches.
- `double min = 0`: The scale's least value.
- `double max = 100`: The scale's greatest value.
- `double step = 1`: The step the scale settles on: 1 kg.
- `int majorEvery = 10`: How many steps between numbered ticks: 10.
- `String? label`: Its name, over the scale: Weight.
- `RawChartValueFormat? valueFormat`: How the value is written: suffix ' kg'.
- `String? semanticLabel`: The name for a screen reader; null uses `label`.
- `ValueChanged<double>? onChangeStart`: Called with the value when a drag or a key starts to move it.
- `ValueChanged<double>? onChangeEnd`: Called with the value the scale settles on when a move ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`RetroDesktopSurface`](page.md).

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: RetroDesktopRulerPicker(
        value: kilograms,
        min: 30,
        max: 150,
        label: 'Weight',
        valueFormat: const RawChartValueFormat(suffix: ' kg'),
        onChanged: (next) => setState(() => kilograms = next),
      ),
    ),
  );
}
```
