# Slider: `Fluent2Slider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`Fluent2SpinButton`](number-field.md) for an exact number.
- [`Fluent2RangeSlider`](range-slider.md) for a lowest and a highest value.
- [`Fluent2DialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`Fluent2Slider(…)`

- `required double value`: Current volume on the track.
- `required ValueChanged<double>? onChanged`: Receives the new volume.
- `required String semanticLabel`: Names the volume control.
- `double min = 0`: The value at the track's start.
- `double max = 100`: Highest volume the thumb can reach.
- `double? step`: Distance between adjacent values.
- `Fluent2SliderSize size = Fluent2SliderSize.medium`: Fluent's `size`: the track's and thumb's size.
- `String Function(double)? valueLabel`: The spoken value; null says the number.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the thumb is let go.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `MouseCursor? mouseCursor`: The cursor over the rail and the thumb; a `WidgetStateMouseCursor` resolves per state (disabled, dragged), as material_ui's `Slider` resolves its own.

## Its pieces

`Fluent2SliderSize`: `small`, `medium`

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Slider(
          value: volume,
          max: 100,
          step: 5,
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
