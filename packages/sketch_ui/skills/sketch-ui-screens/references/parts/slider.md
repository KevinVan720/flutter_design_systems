# Slider: `SketchSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`SketchNumberField`](number-field.md) for an exact number.
- [`SketchRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`SketchDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`SketchSlider(…)`

- `required double value`: Where the thumb is.
- `required ValueChanged<double>? onChanged`: Called as it moves; null turns the slider off.
- `double min = 0`: The least value.
- `double max = 1`: The most.
- `int? divisions`: How many steps the line has; smooth when null.
- `String? semanticLabel`: Its name, for a screen reader.
- `String Function(double)? valueText`: The value as text, for a screen reader ("20 minutes").
- `ValueChanged<double>? onChangeStart`: Called as a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called as it ends.
- `FocusNode? focusNode`: The thumb's focus node.
- `bool autofocus = false`: Whether it takes focus when it first appears.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchSlider(
          value: volume,
          max: 100,
          divisions: 20,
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
