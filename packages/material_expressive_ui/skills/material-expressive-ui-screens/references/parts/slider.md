# Slider: `ExpressiveSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`ExpressiveNumberField`](number-field.md) for an exact number.
- [`ExpressiveRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`ExpressiveDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`ExpressiveSlider(…)`

- `required double value`: Current volume on the track.
- `required ValueChanged<double>? onChanged`: Receives the new volume.
- `ValueChanged<double>? onChangeStart`: Called with the value when a drag or tap begins.
- `ValueChanged<double>? onChangeEnd`: Called with the settled value when a drag, tap or key press ends.
- `double min = 0`: The value at the track's start.
- `double max = 1`: Highest volume the thumb can reach.
- `int steps = 0`: Number of intermediate stops between the endpoints.
- `ExpressiveSliderSize size = ExpressiveSliderSize.extraSmall`: The track size.
- `bool centered = false`: Whether the active track grows from the middle.
- `Widget? icon`: An icon inside the track's start (sizes M, L and XL; not centred).
- `String Function(double)? valueLabel`: The value as the indicator and a screen reader show it; no indicator when null.
- `String? semanticLabel`: Names the volume control.
- `FocusNode? focusNode`: The slider's focus node.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `MouseCursor? mouseCursor`: The cursor over the track and the handle; a `WidgetStateMouseCursor` resolves per state (disabled, dragged), as material_ui's `Slider` resolves its own.

## Its pieces

`ExpressiveSliderSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveSlider(
          value: volume,
          max: 100,
          steps: 19,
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
