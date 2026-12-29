# Slider: `BacklitSlider`

A slider sets a value by moving a handle along a track.

**Use it** for a value people judge by its effect, such as sound or brightness.

**Use instead:**

- [`BacklitNumberField`](number-field.md) for an exact number.
- [`BacklitRangeSlider`](range-slider.md) for a lowest and a highest value.
- [`BacklitDialPicker`](dial-picker.md) for a value people know from a knob, such as the temperature of a room.

## How it is made

`BacklitSlider(…)`

- `required double value`: The current value.
- `required ValueChanged<double>? onChanged`: Receives the value as the knob moves; null turns it off.
- `double min = 0`: The lowest value.
- `double max = 1`: The highest value.
- `int? divisions`: How many steps; null: any value.
- `String? label`: The value in words, shown over the knob while it moves and read by a screen reader.
- `String? semanticLabel`: Names the slider for a screen reader.
- `String Function(double)? semanticFormatterCallback`: What a screen reader says for a value; its share of the whole when null.
- `ValueChanged<double>? onChangeStart`: Called when a drag starts.
- `ValueChanged<double>? onChangeEnd`: Called when a drag ends.
- `FocusNode? focusNode`: Its focus; its own when null.
- `bool autofocus = false`: Whether it takes the focus when the page opens.
- `WidgetStatesController? statesController`: Its states, to read or to set.

## Set the volume

Move the thumb and watch the volume readout change in five-point steps.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitSlider(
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
