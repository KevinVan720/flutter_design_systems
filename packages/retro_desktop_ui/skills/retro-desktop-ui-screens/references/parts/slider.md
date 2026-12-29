# Slider: `RetroDesktopSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`RetroDesktopNumberField`](number-field.md) for an exact number.
- [`RetroDesktopRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`RetroDesktopDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`RetroDesktopSlider(…)`

- `required Widget label`: Names the volume control.
- `required double value`: Current volume on the track.
- `double min = 0`: The lower bound of the supported range.
- `double max = 1`: Highest volume the thumb can reach.
- `int? divisions`: Number of equal intervals on the track.
- `ValueChanged<double>? onChanged`: Receives the new volume.
- `ValueChanged<double>? onChangeEnd`: Reports the value when a slider interaction finishes.
- `String Function(double)? valueLabel`: Formats the value as shown and as spoken.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `bool showLabel = true`: Whether the label stands visibly with it; without, the label is its name for a screen reader alone.
- `double rowWidth = 240`: Width reserved for a row of options before wrapping.
- `MouseCursor? mouseCursor`: The cursor over the track and the thumb; a `WidgetStateMouseCursor` resolves per state (disabled, dragged), as material_ui's `Slider` resolves its own.

Used with it: [`RetroDesktopSurface`](page.md).

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopSlider(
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
    ),
  );
}
```
