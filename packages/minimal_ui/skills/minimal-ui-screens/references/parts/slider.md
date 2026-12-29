# Slider: `MinimalSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`MinimalNumberField`](number-field.md) for an exact number.
- [`MinimalRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`MinimalDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`MinimalSlider(…)`

- `Widget? label`: Names the volume control.
- `required double value`: Current volume on the track.
- `ValueChanged<double>? onChanged`: Receives the new volume.
- `ValueChanged<double>? onChangeEnd`: The value when a drag or a key press settles.
- `double min = 0`: The least value the thumb reaches (0 by default).
- `double max = 1`: Highest volume the thumb can reach.
- `int? divisions`: Number of equal intervals on the track.
- `String? valueLabel`: The current value's figure (`10`, `70%`), printed in mono, `unit` after it.
- `String Function(double)? format`: How each figure prints ((v) => '${(v * 100).round()}%'), on the line and to a screen reader. Figures and symbols only.
- `String? unit`: The word after the figure ("pages", "min"), announced with every value.
- `Widget? leadingIcon`: Glyphs at the track's ends (a quiet speaker, a loud one).
- `Widget? trailingIcon`: A glyph after the track.
- `bool showLabel = true`: Whether the label prints over the track.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `MouseCursor? mouseCursor`: The cursor over the track and the thumb; a `WidgetStateMouseCursor` resolves per state (disabled, dragged), as material_ui's `Slider` resolves its own.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalSlider(
          value: volume,
          max: 100,
          divisions: 20,
          label: Text('Volume'),
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```
