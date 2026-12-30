# Slider: `ComicSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`ComicNumberField`](number-field.md) for an exact number.
- [`ComicRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`ComicDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`ComicSlider(…)`

- `required String label`: Names the volume control.
- `required double value`: Current volume on the track.
- `double min = 0`: The lowest value.
- `double max = 1`: Highest volume the thumb can reach.
- `int? divisions`: Number of equal intervals on the track.
- `ValueChanged<double>? onChanged`: Receives the new volume.
- `ValueChanged<double>? onChangeEnd`: Called with the value when the user is done.
- `String Function(double)? valueLabel`: Formats a value; null: percent of the range.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool quiet = false`: Whether the label and the value above it are left out.
- `double rowWidth = 200`: The width in a row, where there is no width to fill.
- `bool autofocus = false`
- `MouseCursor? mouseCursor`: The mouse cursor.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicSlider(
          value: volume,
          max: 100,
          divisions: 20,
          label: 'Volume',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```
