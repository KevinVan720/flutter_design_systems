# Slider: `ClaySlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`ClayNumberField`](number-field.md) for an exact number.
- [`ClayRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`ClayDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`ClaySlider(…)`

- `required double value`: Where the ball sits.
- `required ValueChanged<double>? onChanged`: The new value as the ball moves; null turns the slider off.
- `double min = 0`: The smallest value.
- `double max = 1`: The groove's end.
- `int? divisions`: How many steps it snaps to; null: any value.
- `ValueChanged<double>? onChangeStart`: Called when a drag begins.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.
- `String? semanticLabel`: What a screen reader calls it.
- `String Function(double)? semanticFormatterCallback`: How a screen reader says the value ((v) => '${v.round()} km'); null reads a percentage, as Flutter's Slider does.
- `FocusNode? focusNode`
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClaySlider(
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
