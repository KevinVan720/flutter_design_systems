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
- `double min = 0`: Its least value.
- `double max = 1`: Highest volume the thumb can reach.
- `int? divisions`: Number of equal intervals on the track.
- `Axis axis = Axis.horizontal`: Which way it runs.
- `int? ticks`: How many tick marks it is engraved with; by default its `divisions` (up to 20), else 10.
- `ValueChanged<double>? onChangeStart`: Called as a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called as a drag ends.
- `String? semanticLabel`: Names the volume control.
- `String Function(double)? semanticFormatter`: How a screen reader says a value.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `MouseCursor? mouseCursor`: The cursor over the slot and the cap; a `WidgetStateMouseCursor` resolves per state (disabled, dragged), as material_ui's `Slider` resolves its own.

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
