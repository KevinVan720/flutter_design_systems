# Slider: `GlossSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`GlossStepper`](number-field.md) for an exact number.
- [`GlossRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`GlossDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`GlossSlider(…)`

- `required double value`: Current volume on the track.
- `required ValueChanged<double>? onChanged`: Receives the new volume.
- `double min = 0`: The least value.
- `double max = 1`: Highest volume the thumb can reach.
- `int? divisions`: Number of equal intervals on the track.
- `ValueChanged<double>? onChangeStart`: Called when a drag or a key starts to move it.
- `ValueChanged<double>? onChangeEnd`: Called when it comes to rest.
- `String? semanticLabel`: Names the volume control.
- `String Function(double)? semanticFormatterCallback`: How a screen reader says the value ((v) => '${v.round()} km'); null reads a percentage, as Flutter's Slider does.
- `GlossStyle? thumbStyle`: Style of the moving bead, over the theme's slider thumb.
- `GlossStyle? trackStyle`: Style of the recessed track, over the theme's slider track.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossSlider(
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
