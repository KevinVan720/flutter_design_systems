# Slider: `AuroraSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`AuroraNumberField`](number-field.md) for an exact number.
- [`AuroraRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`AuroraDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`AuroraSlider(…)`

- `required double value`: The current value.
- `required ValueChanged<double>? onChanged`: Called with the new value as the knob moves. Null disables the slider.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: The number of steps. Null allows any value.
- `String? label`: The value as text. It shows above the knob while you drag, and a screen reader reads it.
- `String? semanticLabel`: The name of the slider, for a screen reader.
- `String Function(double)? semanticFormatterCallback`: How a screen reader says a value. By default as a percentage.
- `ValueChanged<double>? onChangeStart`: Called with the value when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called with the value when a drag ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read or to set.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraSlider(
          value: volume,
          max: 100,
          divisions: 20,
          semanticLabel: 'Volume',
          label: '${volume.round()}%',
          onChanged: (next) => setState(() => volume = next),
        ),
        const SizedBox(height: 12),
        Text('Volume ${volume.round()}%'),
      ],
    ),
  );
}
```
