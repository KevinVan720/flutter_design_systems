# Slider: `WeSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`WeNumberField`](number-field.md) for an exact number.
- [`WeRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`WeDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`WeSlider(…)`

- `required double value`: Where it stands.
- `required ValueChanged<double>? onChanged`: Called with each value a drag or a key asks for; null turns it off.
- `double min = 0`: The least value.
- `double max = 1`: The most.
- `int? divisions`: How many steps it moves in; any value when null.
- `String? label`: The value in words, after the line.
- `String? semanticLabel`: What a screen reader calls it.
- `String Function(double)? semanticFormatterCallback`: What a screen reader says for a value; its share of the whole when null.
- `ValueChanged<double>? onChangeStart`: Called with the value as a drag begins.
- `ValueChanged<double>? onChangeEnd`: Called with the value as it ends.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeSlider(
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
