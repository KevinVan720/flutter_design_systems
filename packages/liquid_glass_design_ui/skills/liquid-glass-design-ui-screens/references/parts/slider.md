# Slider: `GlassSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`GlassNumberField`](number-field.md) for an exact number.
- [`GlassRangeSlider`](range-slider.md) for a lowest and a highest value.

## How it is made

`GlassSlider(…)`

- `required double value`: Where the knob is, from `min` to `max`.
- `required ValueChanged<double>? onChanged`: Called while the knob is pulled, and once more with where it will rest; also for keys and screen readers.
- `ValueChanged<double>? onChangeStart`: Called with the value when the knob is touched, and when it is let go.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the knob is touched, and when it is let go.
- `double min = 0`: The values at the two ends.
- `double max = 1`: The values at the two ends.
- `double? step`: How far the values the knob can rest on are apart; anywhere when null.
- `List<GlassSliderTick>? ticks`: Marks under the line. Without a `step`, marks without a name are the only values, and marks with one catch the knob close by.
- `double? neutralValue`: The value from which the line is coloured to the knob; from its start when null.
- `bool showThumb = true`: Whether it has a knob; without one the line is pulled from anywhere.
- `Color? color`: The colour of the line up to the knob; a blue when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: What a screen reader calls it.
- `String Function(double)? semanticFormatterCallback`: How a screen reader says a value; as a share of the way in percent when null.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`GlassSliderTick(value, …)`

- `double value`: Where it is, from the slider's min to its max.
- `String? label`: Its name: what a screen reader says at `value`.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SetVolume extends StatefulWidget {
  const SetVolume({super.key});

  @override
  State<SetVolume> createState() => _SetVolumeState();
}

class _SetVolumeState extends State<SetVolume> {
  double volume = 40;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassSlider(
          value: volume,
          max: 100,
          step: 5,
          ticks: const [
            GlassSliderTick(0),
            GlassSliderTick(25),
            GlassSliderTick(50),
            GlassSliderTick(75),
            GlassSliderTick(100),
          ],
          semanticLabel: 'Volume',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```
