# Slider: `LacquerSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`LacquerNumberField`](number-field.md) for an exact number.
- [`LacquerRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`LacquerDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`LacquerSlider(…)`

- `required double value`: Where the knob is.
- `required ValueChanged<double>? onChanged`: Called as it moves; null turns it off.
- `double min = 0`: The least value.
- `double max = 1`: The most.
- `int? divisions`: How many steps; smooth when null.
- `String? semanticLabel`: Its name, for a screen reader.
- `String Function(double)? valueText`: The value as text, for a screen reader.
- `ValueChanged<double>? onChangeStart`: Called as a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called as it ends.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `MouseCursor? mouseCursor`: The cursor over the track and the thumb; a `WidgetStateMouseCursor` resolves per state (disabled, dragged), as material_ui's `Slider` resolves its own.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerSlider(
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
