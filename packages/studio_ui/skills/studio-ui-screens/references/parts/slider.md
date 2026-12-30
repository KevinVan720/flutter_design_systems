# Slider: `StudioFader`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`StudioStepper`](number-field.md) for an exact number.
- [`StudioRangeFader`](range-slider.md) for a lowest and a highest value.
- [`StudioKnob`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`StudioFader(…)`

- `required double value`: Current volume on the track.
- `required ValueChanged<double>? onChanged`: Receives the new volume.
- `double min = 0`: The least value.
- `double max = 1`: Highest volume the thumb can reach.
- `int? divisions`: Number of equal intervals on the track.
- `Axis axis = Axis.horizontal`: Whether it is horizontal or vertical.
- `int? ticks`: How many marks it has; null uses `divisions`, up to 20, or 10 when it moves freely.
- `ValueChanged<double>? onChangeStart`: Called when a drag begins.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.
- `String? semanticLabel`: Names the volume control.
- `String Function(double)? semanticFormatter`: The value as a screen reader says it.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `MouseCursor? mouseCursor`: The mouse cursor.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioFader(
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
