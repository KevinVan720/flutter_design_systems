# Ruler picker: `GlassRulerPicker`

A ruler picker sets a number by sliding a scale under a fixed mark, as on a tape measure.

**Use it** for a long range with small steps, such as a weight or a length.

**Use instead:**

- [`GlassSlider`](slider.md) for a short range, or a rough value.
- [`GlassNumberField`](number-field.md) for a number people know and type.

## How it is made

`GlassRulerPicker(…)`

- `required double value`: The value under the fixed place, from `min` to `max`.
- `required ValueChanged<double>? onChanged`: Called as the scale slides, by a finger, a mouse, a wheel or a throw, and for keys and screen readers.
- `ValueChanged<double>? onChangeStart`: Called with the value when a finger or the mouse takes the scale, and when it comes to rest after it is let go.
- `ValueChanged<double>? onChangeEnd`: Called with the value when a finger or the mouse takes the scale, and when it comes to rest after it is let go.
- `required double min`: The values at the two ends.
- `required double max`: The values at the two ends.
- `double? interval`: How far apart two marks are: one kilogram.
- `int majorEvery = 10`: Every how many marks one is darker: ten.
- `double? step`: How far an arrow key or a screen reader goes at once; `interval` when null.
- `double? origin`: A value marked with a dot beside the scale, as Photos marks no turn at all.
- `Axis axis = Axis.horizontal`: Which way the scale runs.
- `Color? color`: The colour of the lit mark; the page's accent when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: What a screen reader calls it.
- `String Function(double)? semanticFormatterCallback`: What a screen reader hears for a value.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Set your weight

The scale starts at 68 kg. Drag it, or fling it and let it settle on a whole kilogram. With the picker focused, arrow keys move one kilogram and Page Up and Page Down ten.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SetWeight extends StatefulWidget {
  const SetWeight({super.key});

  @override
  State<SetWeight> createState() => _SetWeightState();
}

class _SetWeightState extends State<SetWeight> {
  double kg = 68;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${kg.round()} kg'),
        const SizedBox(height: 12),
        GlassRulerPicker(
          semanticLabel: 'Weight',
          semanticFormatterCallback: (kg) => '${kg.round()} kg',
          min: 30,
          max: 200,
          interval: 1,
          value: kg,
          onChanged: (next) => setState(() => kg = next),
        ),
      ],
    ),
  );
}
```
