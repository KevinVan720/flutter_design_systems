# Slider: `NeumorphicSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`NeumorphicNumberField`](number-field.md) for an exact number.
- [`NeumorphicRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`NeumorphicKnob`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`NeumorphicSlider(…)`

- `FocusNode? focusNode`: An optional focus node for the control; it uses its own when null.
- `bool autofocus = false`: Whether the control takes focus when it first appears.
- `required double value`: Current volume on the track.
- `String semanticLabel = ''`: Names the volume control.
- `double min = 0`: The lower bound of the value range.
- `double max = 1`: Highest volume the thumb can reach.
- `int? divisions`: Number of equal intervals on the track.
- `ValueChanged<double>? onChanged`: Receives the new volume.
- `ValueChanged<double>? onChangeEnd`: The committed level after a pointer gesture or keyboard change.
- `String Function(double)? valueLabel`: Formats the value a screen reader hears, and the values a step either side.
- `MouseCursor? mouseCursor`: The cursor over the groove and the thumb; a `WidgetStateMouseCursor` resolves per state (disabled, dragged), as material_ui's `Slider` resolves its own.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicSlider(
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
