# Slider: `HologramSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`HologramNumberField`](number-field.md) for an exact number.
- [`HologramRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`HologramDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`HologramSlider(…)`

- `required double value`: The value.
- `required ValueChanged<double>? onChanged`: Called as it moves; null turns it off.
- `double min = 0`: The least value.
- `double max = 1`: The most value.
- `int? divisions`: How many steps the range has; null for any value.
- `String? semanticLabel`: What a screen reader calls it.
- `String Function(double)? semanticFormatterCallback`: What a screen reader says for a value; its share of the whole when null.
- `ValueChanged<double>? onChangeStart`: Called as a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called as a drag ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramSlider(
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
